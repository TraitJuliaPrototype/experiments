# W-175: if Base's (and Core's) functions and types that Base neither exports nor declares `public`
# were owner-only, which methods would be pirates? Counts the methods, defined in a module outside
# Julia's own (Core, Base, Main, the standard libraries), of
#   - a function whose binding is in Base or Core (or a submodule) and is not public there;
#   - a constructor of such a type.
# Also counts the same for exported or public names, as the scale.
# Usage: julia --project=<env> census.jl <Package> ...      (each package is loaded first)
for p in ARGS
    @eval using $(Symbol(p))
end
const STDLIB = Set(Symbol.(readdir(Sys.STDLIB)))
isjulia(m::Module) = (r = Base.moduleroot(m); r === Base || r === Core || r === Main || nameof(r) in STDLIB || nameof(r) === :Compiler)
inbase(m::Module) = (r = Base.moduleroot(m); r === Base || r === Core)
function owner_binding(@nospecialize(ft))
    ft = Base.unwrap_unionall(ft)
    if ft isa DataType && ft <: Type && length(ft.parameters) == 1   # a constructor: Type{T}
        T = Base.unwrap_unionall(ft.parameters[1])
        T isa DataType || return nothing
        return (T.name.module, T.name.name, :constructor)
    end
    ft isa DataType || return nothing
    isdefined(ft, :instance) || return nothing
    return (ft.name.module, ft.name.singletonname, :function)
end
# public: the object is exported or declared public by any of Julia's own modules (Base, Core, their
# submodules, the standard libraries): a standard library's re-export counts
const PUBLIC = IdSet{Any}()
function collect_public(m::Module, seen)
    m in seen && return; push!(seen, m)
    for n in names(m; all = true)
        isdefined(m, n) || continue
        v = getglobal(m, n)
        Base.ispublic(m, n) && push!(PUBLIC, v)
        v isa Module && parentmodule(v) === m && v !== m && collect_public(v, seen)
    end
end
let seen = Set{Module}()
    for m in Base.loaded_modules_array(); isjulia(m) && collect_public(m, seen); end
    collect_public(Base, seen); collect_public(Core, seen)
end
counts = Dict{Symbol,Int}()
bypkg = Dict{String,Int}(); byname = Dict{String,Int}(); examples = Dict{String,String}()
Base.visit(Core.methodtable) do m
    isjulia(m.module) && return
    sig = Base.unwrap_unionall(m.sig)
    sig isa DataType && length(sig.parameters) >= 1 || return
    ft = sig.parameters[1]
    # a keyword method's owner is the function it is a method of (after the NamedTuple)
    ft === typeof(Core.kwcall) && length(sig.parameters) >= 3 && (ft = sig.parameters[3])
    ob = owner_binding(ft)
    ob === nothing && return
    mod, name, kind = ob
    inbase(mod) || return
    pub = isdefined(mod, name) && getglobal(mod, name) in PUBLIC
    k = Symbol(pub ? "public_" : "internal_", kind)
    counts[k] = get(counts, k, 0) + 1
    if !pub
        pk = string(Base.moduleroot(m.module))
        bypkg[pk] = get(bypkg, pk, 0) + 1
        key = string(mod, ".", name)
        byname[key] = get(byname, key, 0) + 1
        haskey(examples, key) || (examples[key] = string(m.module, " ", m.file, ":", m.line))
    end
end
println("packages loaded: ", join(ARGS, ", "), "; modules outside Julia: ", count(m -> !isjulia(m), Base.loaded_modules_array()))
for k in sort(collect(keys(counts))); println(rpad(k, 22), counts[k]); end
println("\n-- the internal-name methods by package")
for (k, v) in sort(collect(bypkg); by = x -> -x[2]); println(lpad(v, 6), "  ", k); end
println("\n-- by Base name, with one example")
for (k, v) in sort(collect(byname); by = x -> -x[2]); println(lpad(v, 6), "  ", rpad(k, 40), examples[k]); end
