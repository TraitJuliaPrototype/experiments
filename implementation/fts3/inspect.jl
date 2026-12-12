# E-581 (FT-S3): what a package image holds. Restores the image file (as `_include_from_serialized` does, with
# `completeinfo`, as PkgCacheInspector does) after loading its dependencies, and prints its section sizes, the code
# instances it brings for other modules' methods (by the owner of the method, and the largest by method), its own
# methods' instances and code, and its module's largest globals.
#     julia --project=<env> inspect.jl <ji> <so> <package name>
ji, so, pname = ARGS
io = open(ji); Base.isvalid_cache_header(io); _, _, depmodnames, _ = Base.parse_cache_header(io, ji); close(io)
depmods = Any[]
for (key, bid) in depmodnames
    M = Base.require(key)
    Base.module_build_id(M) == bid || println("note: ", key, " has another build id than the image recorded")
    push!(depmods, M)
end
sv = ccall(:jl_restore_package_image_from_file, Any, (Cstring, Any, Cint, Cstring, Cint), so, depmods, 1, pname, 0)
sv isa Exception && (println("restore failed: ", sv); exit(1))
restored, init_order, internal_methods, extext_methods, new_ext_cis, method_roots_list, cs = sv
println("files: ji ", filesize(ji), " bytes, so ", filesize(so), " bytes")
println("sections: sysdata ", cs[1], ", isbitsdata ", cs[2], ", symboldata ", cs[3], ", tagslist ", cs[4], ", reloclist ", cs[5],
        ", gvarlist ", cs[6], ", fptrlist ", cs[7])
CC = Base.Compiler
srcsize(ci) = isdefined(ci, :inferred) ? (x = ci.inferred; x isa String ? sizeof(x) : x isa Core.CodeInfo ? Base.summarysize(x) : 0) : 0
root(m::Method) = Base.moduleroot(m.module)
pm = [m for m in restored if m isa Module]
mymods = Set{Module}(pm)
function grp!(d, k, ci)
    a = get(d, k, (0, 0, 0)); d[k] = (a[1] + 1, a[2] + srcsize(ci), a[3] + (ci.invoke != C_NULL ? 1 : 0))
end
byroot = Dict{String,Tuple{Int,Int,Int}}(); bymeth = Dict{String,Tuple{Int,Int,Int}}(); byowner = Dict{String,Tuple{Int,Int,Int}}()
for ci in new_ext_cis
    ci isa Core.CodeInstance || continue
    mi = CC.get_ci_mi(ci); m = mi.def
    k = m isa Method ? string(root(m)) : string(m)
    grp!(byroot, k, ci)
    grp!(bymeth, m isa Method ? string(m.module, ".", m.name) : string(m), ci)
    grp!(byowner, ci.owner === nothing ? "nothing (Julia's cache)" : string(typeof(ci.owner)), ci)
end
pr(title, d; n = 30) = (println(title); for (k, (c, s, nat)) in first(sort(collect(d); by = x -> -x[2][2]), n)
    println("  ", rpad(k, 70), lpad(c, 7), " instances ", lpad(s, 10), " bytes of code  ", nat, " with native code") end)
println("external code instances (new_ext_cis): ", length(new_ext_cis))
pr("  by the owner's root module of the method:", byroot)
pr("  by the cache owner:", byowner)
pr("  by method, the 40 largest:", bymeth; n = 40)
# the image's own methods
nm = 0; nmi = 0; nci = 0; ncs = 0; own = Dict{String,Tuple{Int,Int,Int}}()
for x in internal_methods
    x isa Method || continue
    global nm += 1
    for mi in Base.specializations(x)
        mi isa Core.MethodInstance || continue
        global nmi += 1
        isdefined(mi, :cache) || continue
        ci = mi.cache
        while ci isa Core.CodeInstance
            global nci += 1; global ncs += srcsize(ci)
            grp!(own, ci.owner === nothing ? "nothing (Julia's cache)" : string(typeof(ci.owner)), ci)
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
end
println("the image's own methods: ", nm, "; their instances ", nmi, "; code instances ", nci, ", ", ncs, " bytes of code; extext methods ", length(extext_methods))
pr("  their code instances by cache owner:", own)
# the module's globals
for M in pm
    gs = Tuple{Symbol,Int}[]
    for n in names(M; all = true, imported = false)
        isdefined(M, n) || continue
        v = getglobal(M, n)
        (v isa Module || v isa Function || v isa Type) && continue
        push!(gs, (n, Base.summarysize(v)))
    end
    sort!(gs; by = x -> -x[2])
    println("module ", M, ": its largest globals (not functions, types, modules): ", join(["$(n) $(s)" for (n, s) in first(gs, 10)], ", "))
end
# the check's residuals kept in the image (rule 19's second net) and the own methods' instances by what they are at
hasstandin(@nospecialize(t)) = try CC.has_standin(t) catch; false end
for M in pm
    isdefined(M, :__tw_residuals__) || continue
    v = getglobal(M, :__tw_residuals__)
    println("residuals in ", M, ": ", length(v), " entries; by length: ",
            join(["$k: $n" for (k, n) in sort(collect(Dict(l => count(r -> length(r) == l, v) for l in unique(length.(v)))))], ", "))
    fs = Dict{String,Int}(); pats = Set{Any}(); nstand = 0; whatbytes = 0; distinct = Set{Any}()
    for r in v
        fs[string(r[2])] = get(fs, string(r[2]), 0) + 1
        push!(pats, r[3]); push!(distinct, (r[2], r[3]))
        any(x -> x isa Type && hasstandin(x), r) && (nstand += 1)
        for x in r; x isa String && (whatbytes += sizeof(x)); end
    end
    println("  distinct patterns ", length(pats), "; distinct (function, pattern) ", length(distinct), "; entries holding a stand-in type ", nstand,
            "; bytes of text ", whatbytes, "; summarysize of the vector without the methods it names: ",
            Base.summarysize(Any[Any[x for x in r if !(x isa Method || x isa Function)] for r in v]))
    println("  by function, the first 15: ", join(["$k $n" for (k, n) in first(sort(collect(fs); by = x -> -x[2]), 15)], ", "))
    for r in first(v, 3); println("  e.g. ", first(repr(r), 300)); end
end
st = Dict{String,Int}()
for x in internal_methods
    x isa Method || continue
    for mi in Base.specializations(x)
        mi isa Core.MethodInstance || continue
        k = string(hasstandin(mi.specTypes) ? "at a stand-in" : "no stand-in", isdefined(mi, :cache) ? ", with code" : ", no code")
        st[k] = get(st, k, 0) + 1
    end
end
println("the own methods' instances: ", join(["$k $n" for (k, n) in st], "; "))
# the code at a stand-in, each code instance's owner and worlds (T-194)
for x in internal_methods
    x isa Method || continue
    for mi in Base.specializations(x)
        mi isa Core.MethodInstance && isdefined(mi, :cache) && hasstandin(mi.specTypes) || continue
        ci = mi.cache
        while ci isa Core.CodeInstance
            println("  at a stand-in: ", x.name, " owner ", typeof(ci.owner), " worlds ", ci.min_world, " to ", ci.max_world == typemax(UInt) ? "∞" : ci.max_world,
                    " inferred ", isdefined(ci, :inferred) ? typeof(ci.inferred) : "-", " invoke ", ci.invoke != C_NULL)
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
end
# sizes: the own methods' instances by kind, the external code instances by kind (summarysize, methods, modules and
# functions excluded), and examples
ex = Union{Method,Module,Function,Core.MethodTable,Core.TypeName}
kinds = Dict{String,Vector{Any}}()
for x in internal_methods
    x isa Method || continue
    for mi in Base.specializations(x)
        mi isa Core.MethodInstance || continue
        k = string(hasstandin(mi.specTypes) ? "at a stand-in" : "no stand-in", isdefined(mi, :cache) ? ", with code" : ", no code")
        push!(get!(() -> Any[], kinds, k), mi)
    end
end
for (k, v) in kinds
    println("own instances ", k, ": ", length(v), ", summarysize ", Base.summarysize(v; exclude = ex))
    for mi in first(v, 4); println("    ", first(string(mi.specTypes), 220)); end
end
ek = Dict{String,Vector{Any}}()
for ci in new_ext_cis
    ci isa Core.CodeInstance || continue
    mi = CC.get_ci_mi(ci)
    push!(get!(() -> Any[], ek, hasstandin(mi.specTypes) ? "at a stand-in" : "no stand-in"), ci)
end
for (k, v) in ek
    println("external code instances ", k, ": ", length(v), ", summarysize ", Base.summarysize(v; exclude = ex))
    k == "at a stand-in" && for ci in first(v, 6); println("    ", first(string(CC.get_ci_mi(ci).specTypes), 220)); end
end
# a relative size per category: each serialized by the Serialization standard library (an indicator, not the image's
# encoding): the own instances' types by kind, the external code instances' types (those the image without the check
# lacks apart, by a list the 'without' run writes), the residuals without the methods and functions they name
using Serialization
ser(x) = (io = IOBuffer(); try serialize(io, x); position(io) catch e; -1 end)
for (k, v) in kinds
    println("serialized: own instances ", k, ", their types: ", ser(Any[mi.specTypes for mi in v]), " bytes")
end
extypes = [string(CC.get_ci_mi(ci).specTypes) for ci in new_ext_cis if ci isa Core.CodeInstance]
lst = joinpath(dirname(ji), "..", string(basename(dirname(ji)), ".exttypes"))
if endswith(dirname(ji), "-without")
    write(lst, join(extypes, "\n"))
else
    wo = replace(lst, "-with.exttypes" => "-without.exttypes")
    old = isfile(wo) ? Set(split(read(wo, String), "\n")) : Set{String}()
    extra = [ci for ci in new_ext_cis if ci isa Core.CodeInstance && !(string(CC.get_ci_mi(ci).specTypes) in old)]
    byr = Dict{String,Int}()
    for ci in extra; k = string(Base.moduleroot((CC.get_ci_mi(ci).def::Method).module)); byr[k] = get(byr, k, 0) + 1; end
    println("external code instances the image without the check lacks: ", length(extra), " (", join(["$k $n" for (k, n) in byr], ", "),
            "); their types serialized: ", ser(Any[CC.get_ci_mi(ci).specTypes for ci in extra]), " bytes; their methods: ",
            join(unique([string((CC.get_ci_mi(ci).def::Method).name) for ci in extra])[1:min(end, 40)], " "))
end
for M in pm
    isdefined(M, :__tw_residuals__) || continue
    v = getglobal(M, :__tw_residuals__)
    println("serialized: residuals without the methods and functions: ", ser(Any[Any[x for x in r if !(x isa Method || x isa Function)] for r in v]), " bytes")
end
# back-edges of the own methods' instances: to what code they point (a code instance of the check's own cache, owner a
# `ClosedCheck`, would bring the check's dropped code into the image)
be = Dict{String,Int}(); nbe = 0
for x in internal_methods
    x isa Method || continue
    for mi in Base.specializations(x)
        mi isa Core.MethodInstance || continue
        isdefined(mi, :backedges) || continue
        for e in mi.backedges
            global nbe += 1
            k = e isa Core.CodeInstance ? string("code instance, owner ", e.owner === nothing ? "nothing" : typeof(e.owner),
                                                 e.max_world == typemax(UInt) ? "" : ", ended") : string(typeof(e))
            be[k] = get(be, k, 0) + 1
        end
    end
end
println("back-edges of the own instances: ", nbe, ": ", join(["$k $n" for (k, n) in sort(collect(be); by = x -> -x[2])], "; "))
# and the code instances in the own methods' caches: by owner, ended or not, and the bytes of code they keep
cc = Dict{String,Tuple{Int,Int}}()
for x in internal_methods
    x isa Method || continue
    for mi in Base.specializations(x)
        mi isa Core.MethodInstance || continue
        isdefined(mi, :cache) || continue
        ci = mi.cache
        while ci isa Core.CodeInstance
            k = string(ci.owner === nothing ? "nothing" : typeof(ci.owner), ci.max_world == typemax(UInt) ? "" : ", ended")
            a = get(cc, k, (0, 0)); cc[k] = (a[1] + 1, a[2] + srcsize(ci))
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
end
println("code instances in the own caches by owner: ", join(["$k $(n[1]) ($(n[2]) bytes)" for (k, n) in cc], "; "))
