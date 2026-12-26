# What a call binds the callee's type variables to (E-1015). Shared by calls.jl (what a package's check reads) and prog.jl (what a program's build reads).
module Bindings
using TraitWorld
const TW = TraitWorld; const B = TW.Bounds; const CC = Base.Compiler

"What a binding is: `:one` for one type that values have (a stand-in is one), and for a value in a type's place."
function kind(@nospecialize(b))
    b isa TypeVar && return :left_open           # (the call's types do not say it: a value known by its trait, or an abstract place)
    b isa Type || return :one
    b === Union{} && return :bottom
    b === Any && return :Any
    if b isa Union
        us = Base.uniontypes(b)
        return Missing in us ? :missing_union : Nothing in us ? :nothing_union : :other_union
    end
    B.is_box_type(b) && return :box
    TW._istrait_type(b) && return :trait
    b isa DataType && b.name === Type.body.name && return :type_object
    return isconcretetype(b) ? :one : :abstract
end

"Where the variables of `m` stand: `variable => (:container, :trait_parameter, :Type, :value)`, those that hold."
function places(m::Method)
    out = Pair{TypeVar,Vector{Symbol}}[]
    s = m.sig
    while s isa UnionAll; push!(out, s.var => Symbol[]); s = s.body; end
    put(v, p) = for (w, ps) in out; w === v && !(p in ps) && push!(ps, p); end
    function walk(@nospecialize(T), p::Symbol, d::Int = 0)
        d > 20 && return
        if T isa TypeVar; put(T, p)
        elseif T isa Core.TypeofVararg; isdefined(T, :T) && walk(T.T, p, d + 1); isdefined(T, :N) && T.N isa TypeVar && put(T.N, :value)
        elseif T isa Union; walk(T.a, p, d + 1); walk(T.b, p, d + 1)
        elseif T isa UnionAll; walk(T.body, p, d + 1); walk(T.var.ub, p === :value ? :value : p, d + 1)
        elseif T isa DataType
            isT, isB = T.name === Type.body.name, B.is_box_type(T)
            q = T.name === Tuple.name ? p : isT ? (p === :value ? :Type : p) : TW._istrait_type(T) ? :trait_parameter : isB ? p : :container
            for x in T.parameters; walk(x, q, d + 1); end
        end
    end
    foreach(x -> walk(x, :value), (s::DataType).parameters)
    # (a variable in another's bound, `I <: Iterable{T}`)
    for (v, _) in out; v.ub isa Union{DataType,UnionAll} && walk(v.ub, :value); end
    return out
end
inside(ps) = any(p -> p !== :value, ps)

"Whose method the callee is."
function whose(m::Method)
    B.is_julias(m.module) && return B.within(m.module, TW) ? :library : :julia
    (B.of_library(m) || TW._is_trait_method(m)) && return :library
    B.implicit_ctor(m) && return :julias_constructor
    TW._module_mode(m.module) == 0 && !(nameof(m.module) in TWELVE) && !(m.module in EXTRA) && return :unchecked
    return m in get!(() -> IdSet{Method}(B.bounds_entries(m.module)), ENTRIES, m.module) ? :entry : :internal
end
# (ODECore is in no fully typed mode; the check is asked of it all the same, as stage `uni` did)
const EXTRA = Set{Module}()
const TWELVE = (:TableCore, :CSVCore, :PlotCore, :Backend, :TraitArrayTools, :ODECore, :Uncertain, :RingBuffers, :SortedMaps, :Numerics, :TextTables, :Lab)
const ENTRIES = IdDict{Module,IdSet{Method}}()

"The calls at one member of each union per argument that a call makes."
function splits(@nospecialize(sig))
    u = Base.unwrap_unionall(sig)::DataType
    out = Any[Any[]]
    for p in u.parameters
        us = p isa Union ? Base.uniontypes(p) : Any[p]
        length(out) * length(us) > 64 && return Any[sig]
        out = Any[Any[c; x] for c in out for x in us]
    end
    return Any[Base.rewrap_unionall(Tuple{c...}, sig) for c in out]
end
"`(method, static parameters)` of each method a call may run"
function matches(@nospecialize(sig), world)
    out = Any[]
    for s in splits(sig)
        ms = Base._methods_by_ftype(s, -1, world)
        ms isa Vector || continue
        foreach(mm -> push!(out, (mm.method, mm.sparams)), ms)
    end
    return out
end
txt(@nospecialize(x), n = 300) = first(replace(string(x), r"\s+" => " ", r"TraitWorld\.StandIns\.Opaque_(\d+)_under_([A-Za-z]{1,12})[A-Za-z0-9]*" => s"S\1_\2", r"TraitWorld\.Opaque\{(\d+)\}" => s"S\1", "\t" => " "), n)
at(m::Method) = string(nameof(m.module), "\t", basename(string(m.file)), ":", m.line, "\t", m.name)
"Whether the type `b` stands somewhere in `T`."
function occurs(@nospecialize(b), @nospecialize(T), d::Int = 0)
    T === b && return true
    d > 20 && return false
    T isa Core.TypeofVararg && return isdefined(T, :T) && occurs(b, T.T, d + 1)
    T isa Union && return b isa Union && T == b || occurs(b, T.a, d + 1) || occurs(b, T.b, d + 1)
    T isa UnionAll && return occurs(b, T.var.ub, d + 1) || occurs(b, T.body, d + 1)
    return T isa DataType && any(q -> q isa Type && occurs(b, q, d + 1), T.parameters)
end
# whose binding it is: the caller's signature states it; the caller's own variable or argument is at it (it hands it on); the caller makes it
function origin(@nospecialize(b), mi::Core.MethodInstance)
    b isa TypeVar && return :made
    m = mi.def::Method
    occurs(b, m.sig) && return :stated
    return any(x -> x === b, mi.sparam_vals) || occurs(b, mi.specTypes) ? :handed_on : :made
end
# a row: the caller's line, the callee, the variable, its places, the binding. `julias`: the caller is Julia's code, read by the check at an open value
function rows!(out, mi::Core.MethodInstance, line, m::Method, sps, @nospecialize(sig))
    w = whose(m); caller = mi.def::Method
    for ((v, ps), b) in zip(places(m), sps)
        inside(ps) || continue
        push!(out, (; kind = kind(b), whose = w, caller, line, m, v = v.name, ps = Tuple(ps), b, origin = origin(b, mi), julias = B.is_julias(caller.module), serves = TW._serves_operation(m), sig))
    end
    return out
end
# a value whose type holds such a binding, given to a place typed by a trait: the member's methods run at it, and no call there names it
function enters!(out, mi::Core.MethodInstance, line, m::Method, @nospecialize(sig))
    ps, qs = (Base.unwrap_unionall(m.sig)::DataType).parameters, (Base.unwrap_unionall(sig)::DataType).parameters
    for i in 2:min(length(ps), length(qs))
        P, A = ps[i], qs[i]
        P isa TypeVar && (P = P.ub)
        (P isa Type && A isa DataType && isconcretetype(A) && (TW._istrait_type(P) || B.is_box_type(Base.unwrap_unionall(P)))) || continue
        for b in A.parameters
            k = kind(b); k in (:one, :left_open) || push!(out, (; kind = k, whose = whose(m), caller = mi.def, line, m, v = P, ps = (:trait_place,), b, origin = origin(b, mi), julias = B.is_julias(mi.def.module), serves = false, sig))
        end
    end
end
function print_rows(tag, rows; all = false)
    seen = Set{String}()
    for r in rows
        r.kind === :one && continue
        all || !(r.whose in (:julia, :library)) || continue
        s = string(tag, "\t", r.kind, "\t", r.whose, "\t", r.origin, "\t", r.julias ? "julias_code" : "own_code", "\t", r.serves ? "operation" : "function", "\t", at(r.caller), "\t", r.line, "\t", at(r.m), "\t", txt(r.v, 60), "\t", join(r.ps, "+"), "\t", txt(r.b, 160), "\t", txt(r.sig, 260))
        s in seen || (push!(seen, s); println(s))
    end
end
"the calls (caller, line, method, variable), each once: how many, by the callee's owner, the kind of binding, its origin, and whose code the call stands in"
function print_counts(tag, rows)
    n = Dict{Any,Set{Any}}()
    for r in rows; push!(get!(Set{Any}, n, (r.whose, r.kind, r.kind === :one ? :any : r.origin, r.julias ? "julias_code" : "own_code")), (r.caller, r.line, r.m, r.v)); end
    for (k, s) in sort!(collect(n); by = string); println("COUNT\t", tag, "\t", join(k, "\t"), "\t", length(s)); end
end
end
