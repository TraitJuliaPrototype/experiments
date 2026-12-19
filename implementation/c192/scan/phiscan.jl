# phiscan (C-192, C-193; E-615): in optimized code, a φ whose type does not hold the join of its incoming values' types.
# A φ's type must hold every value that reaches it; a φ typed narrower is the defect of C-192 and C-193 (the inliner
# typed the value that joins an inlined body's returns by a declared result, which is checked after the call, not a
# bound on the body). The invariant holds for any code, a session's or a build's, so the scan reads any code.
#     include("phiscan.jl"); PhiScan.scan_code(src)                      the sites in one `CodeInfo`
#     PhiScan.scan_check(mis; label)                                     the build's check of entries (`closed_check`)
#     PhiScan.scan_session(mods; label)                                  every specialization of the modules' methods,
#                                                                         optimized again under its own policy
#     PhiScan.report(io)                                                 the counts and every site, then `phiscan: …`
module PhiScan
const CC = Base.Compiler

# a site: where (the instance, the label of the scan), the statement, the φ's type, the value and its type
struct Site
    label::String
    mi::Any
    stmt::Int
    phitype::Any
    value::Any
    valuetype::Any
    class::Symbol
    line::String
end
const SITES = Site[]
const JULIATREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const COUNTS = Dict{String,Vector{Int}}()   # label => [codes scanned, φs, sites (disjoint and wider), tested]

function valtype(src::Core.CodeInfo, @nospecialize(v))
    v isa Core.SSAValue && return src.ssavaluetypes[v.id]
    if v isa Core.Argument
        st = src.slottypes
        return st isa Vector && v.n <= length(st) ? st[v.n] : Any
    end
    v isa QuoteNode && return Core.Typeof(v.value)
    if v isa GlobalRef
        # (a constant binding in value position: its value's type; else the binding's declared type)
        isdefined(v.mod, v.name) || return Any
        isconst(v.mod, v.name) && return Core.Typeof(getglobal(v.mod, v.name))
        return Core.get_binding_type(v.mod, v.name)
    end
    return Core.Typeof(v)
end

# the values the code tests (an operand of `isa` or `===`, a π's value): on an edge after such a test Julia's inference
# types a φ by the narrowed value while the value keeps its own type (no π on that edge): vanilla Julia's edge
# narrowing, which a φ typed narrower than such a value need not be a defect
function tested_values(src::Core.CodeInfo)
    t = Set{Any}()
    for st in src.code
        if st isa Core.PiNode
            push!(t, st.val)
        elseif st isa Expr && st.head === :call && length(st.args) >= 3
            f = st.args[1]
            f isa GlobalRef && isdefined(f.mod, f.name) && (f = getglobal(f.mod, f.name))
            (f === isa || f === (===) || f === Core.ifelse || f === Core.typeassert) || continue
            for a in st.args[2:end]
                (a isa Core.SSAValue || a isa Core.Argument) && push!(t, a)
            end
        end
    end
    return t
end

function stmt_line(src::Core.CodeInfo, i::Int)
    try
        lins = Base.IRShow.buildLineInfoNode(src.debuginfo, nothing, i)
        isempty(lins) && return ""
        l = lins[end]
        return string(basename(string(l.file)), ":", l.line)
    catch
        return ""
    end
end

"""
    scan_code(src::CodeInfo; tested = false) -> Vector{Tuple{Int,Any,Any,Any,Symbol}}

Each φ of `src` whose type does not hold an incoming value's type: (statement, φ's type, value, value's type, class).
The class: `:disjoint` (no value of the value's type is of the φ's type: no test can explain it), `:wider` (the
value's type meets the φ's, and the code does not test the value). With `tested = true` also `:tested`: the value's
type meets the φ's and the code tests the value (`isa`, `===`, a π), vanilla Julia's edge narrowing; and `:optional`:
the value's type less `Nothing` and `Missing` is within the φ's (a test on another value its path fixes).
"""
function scan_code(src::Core.CodeInfo; tested::Bool = false)
    out = Tuple{Int,Any,Any,Any,Symbol}[]
    types = src.ssavaluetypes
    types isa Vector || return out
    tv = nothing
    for (i, st) in enumerate(src.code)
        st isa Core.PhiNode || continue
        T = CC.widenconst(types[i])
        for k in 1:length(st.values)
            isassigned(st.values, k) || continue
            v = st.values[k]
            vt = CC.widenconst(valtype(src, v))
            vt <: T && continue
            if !CC.hasintersect(vt, T)
                push!(out, (i, T, v, vt, :disjoint))
            elseif tested && CC.typesubtract(vt, Union{Nothing, Missing}, 8) <: T
                # (a value that may be `nothing` or `missing` at a φ of its other part: Julia's narrowing after a test on
                # a value its own path fixes, `x === nothing` on another φ, which the φ's type reads from the slot)
                push!(out, (i, T, v, vt, :optional))
            else
                tv === nothing && (tv = tested_values(src))
                if v in tv
                    tested && push!(out, (i, T, v, vt, :tested))
                else
                    push!(out, (i, T, v, vt, :wider))
                end
            end
        end
    end
    return out
end

function note!(label::String, @nospecialize(mi), src::Core.CodeInfo)
    c = get!(() -> [0, 0, 0, 0], COUNTS, label)
    c[1] += 1
    c[2] += count(st -> st isa Core.PhiNode, src.code)
    for (i, T, v, vt, cls) in scan_code(src; tested = true)
        cls === :tested || cls === :optional ? (c[4] += 1) : (c[3] += 1)
        push!(SITES, Site(label, mi, i, T, v, vt, cls, stmt_line(src, i)))
    end
    return nothing
end

"""
    scan_check(mis::Vector{Any}; label) -> nothing

The build's check in a session of the entries `mis` (`Compiler.closed_check`, its codes kept), each code scanned.
"""
function scan_check(mis::Vector{Any}; label::String = "check")
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    try
        CC.closed_check(mis, world, nothing; keep)
        for ci in keep.codes
            src = ci.inferred
            src isa Core.CodeInfo || continue
            note!(label, CC.get_ci_mi(ci), src)
        end
    finally
        CC.closed_drop!(keep, world)
    end
    get!(() -> [0, 0, 0, 0], COUNTS, label)
    return nothing
end

# the methods whose module is one of `mods` (or a submodule of one)
function owned(m::Method, mods)
    M = m.module
    while true
        M in mods && return true
        P = parentmodule(M)
        P === M && return false
        M = P
    end
end

"""
    scan_session(mods; label) -> nothing

Every specialization of a method of the modules `mods` that has code in the session's cache, optimized again in the
latest world under the policy its code was compiled in (`facts` where the code instance says so), each code scanned.
"""
scan_session(mods::Union{Vector,Tuple}; label::String = "session") =
    scan_session(m -> owned(m, collect(Module, mods)); label)
function scan_session(pred::Function; label::String = "session")
    world = Base.get_world_counter()
    seen = Set{Tuple{Any,Bool}}()
    work = Tuple{Core.MethodInstance,Bool}[]
    Base.visit(Core.methodtable) do m
        pred(m) || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance || continue
            isdefined(mi, :cache) || continue
            ci = mi.cache
            while true
                if ci.owner === nothing
                    f = CC.ci_policy_facts(ci)
                    (mi, f) in seen || (push!(seen, (mi, f)); push!(work, (mi, f)))
                end
                isdefined(ci, :next) || break
                ci = ci.next
            end
        end
    end
    for (mi, facts) in work
        tt = mi.specTypes
        (tt isa DataType && Base.isdispatchtuple(tt)) || continue
        interp = CC.NativeInterpreter(world; facts)
        r = try
            Base.code_typed_by_type(tt; optimize = true, world, interp)
        catch
            continue
        end
        for (src, _) in r
            src isa Core.CodeInfo && note!(label, mi, src)
        end
    end
    get!(() -> [0, 0, 0, 0], COUNTS, label)
    return nothing
end

# the module a module is under at the top (its own where it is its own parent)
function rootmodule(M::Module)
    while true
        P = parentmodule(M)
        P === M && return M
        M = P
    end
end
"""
    workspace_code(root) -> predicate

The methods of the program's own code: a module under `Main`, a module with no package of its own (a test's anonymous
module), or a package whose directory is under `root` (the workspace: the library, the ports, the forks). Not Core,
Base, the compiler, the standard libraries or a registered package outside the workspace.
"""
function workspace_code(root::String)
    cache = IdDict{Module,Bool}()
    return function (m::Method)
        M = m.module
        return get!(cache, M) do
            # (Base's parent is Main: the walk stops at Core, Base and the compiler first)
            N = M
            while true
                (N === Core || N === Base || N === CC) && return false
                P = parentmodule(N)
                P === N && break
                N = P
            end
            N === Main && return true
            d = pkgdir(N)
            d === nothing && return true
            # (not Julia's own tree: the compiler, the standard libraries)
            startswith(d, JULIATREE) && return false
            return startswith(d, root)
        end
    end
end

function report(io::IO = stdout)
    for (label, c) in sort!(collect(COUNTS); by = first)
        println(io, "phiscan ", label, ": ", c[1], " codes, ", c[2], " φs, ", c[3], " sites, ", c[4], " tested")
    end
    # (one line per site: a code kept twice, or the same φ's value on two edges, is one site)
    seen = Set{Any}()
    uniq = Site[]
    for s in SITES
        k = (s.label, s.mi, s.stmt, s.value)
        k in seen && continue
        push!(seen, k); push!(uniq, s)
    end
    for s in uniq
        println(io, "  ", s.class === :tested || s.class === :optional ? "tested" : "site", " ", s.label, " | ", s.class, " | ", s.mi, " | stmt ",
                s.stmt, " ", s.line, " | φ :: ", s.phitype, " | value ", first(repr(s.value), 60), " :: ", s.valuetype)
    end
    nsites = count(s -> s.class !== :tested && s.class !== :optional, uniq)
    println(io, "phiscan: ", sum(c -> c[1], values(COUNTS); init = 0), " codes, ", nsites, " sites (",
            count(s -> s.class === :disjoint, uniq), " disjoint, ", count(s -> s.class === :wider, uniq), " wider), ",
            count(s -> s.class === :tested, uniq), " tested, ", count(s -> s.class === :optional, uniq), " optional")
    return nothing
end

end # module PhiScan
