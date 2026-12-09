# The audit of fully typed packages (W-192, stage FT-0 of the implementation plan, its §4 and §5.5; the design's §6).
# Read-only: it changes no code of Julia or the library. It defines the opaque stand-in itself (the plan's §3.2).
#
# Per method of a package it builds a check signature (the box at a trait argument, an opaque stand-in at each open
# variable, explicit or implicit), and reads:
#   - the closed check's verdict there (`TraitWorld.fully_typed`, closed and in a session), its refusals, and the
#     statements `Core.throw_methoderror` with no method at the types known (rule 15) in the code it compiled;
#   - a walk over the code at the stand-ins, by plain inference unoptimized: the type tests on a stand-in (rule 7,
#     each narrowed and the branch checked again), tests by methods, generated functions at an open value, calls
#     with no method, and the calls that take an open value (rules 13, 14: to what kind of function);
#   - whether the method's signature and result are declared (rules 5, 6), and whether its result crosses the
#     package's boundary neither concrete nor declared.
module FTAudit

using TraitWorld
const TW = TraitWorld
const CC = Base.Compiler

# --- the stand-ins ---------------------------------------------------------------------------------------------------

# The library's own stand-in where it has one (FT-2: `TraitWorld.Opaque`, `opaque_under`), unless FT_LIB_STANDIN=0
const LIBSTANDIN = isdefined(TW, :Opaque) && get(ENV, "FT_LIB_STANDIN", "1") == "1"
if LIBSTANDIN
    const Opaque = TW.Opaque
else
    "An opaque stand-in for an open variable: a concrete type with no methods but those at `Any`; mutable, so that `===`
    does not fold (the plan's §3.2, probe C2)."
    mutable struct Opaque{N} end
end

const UNDER = Dict{Tuple{Any,Int},Any}()          # (abstract type S, variable) => a fresh opaque type under S
const UNDER_OF = IdDict{Any,Tuple{Any,Int}}()     # the reverse
_sname(@nospecialize(S)) = replace(string(S), r"[^A-Za-z0-9]" => "")[1:min(end, 40)]

"A fresh opaque type under the abstract type `S` for variable `k`: it has `S`'s generic methods only."
function opaque_under(@nospecialize(S), k::Int)
    LIBSTANDIN && return TW.opaque_under(S, k)
    get!(UNDER, (S, k)) do
        name = Symbol("OpaqueUnder_", k, "_", length(UNDER) + 1, "_", _sname(S))
        T = try
            Core.eval(@__MODULE__, :(mutable struct $name <: $S end))
            Base.invokelatest(getglobal, @__MODULE__, name)
        catch
            nothing
        end
        T === nothing || (UNDER_OF[T] = (S, k))
        T
    end
end

"The variable a stand-in stands for, or 0."
function standin_id(@nospecialize(T))
    LIBSTANDIN && return TW.standin_id(T)
    T isa DataType || return 0
    T.name === (Opaque.body::DataType).name && return T.parameters[1]::Int
    u = get(UNDER_OF, T, nothing)
    return u === nothing ? 0 : u[2]
end
is_standin(@nospecialize(T)) = standin_id(T) != 0

"The variables whose stand-ins occur in `T`, at any depth."
function standins_in(@nospecialize(T), acc::Set{Int} = Set{Int}(), depth::Int = 0)
    depth > 12 && return acc
    if T isa CC.Const
        v = T.val
        v isa Type ? standins_in(v, acc, depth + 1) : standins_in(typeof(v), acc, depth + 1)
        return acc
    end
    T isa TypeVar && return standins_in(T.ub, acc, depth + 1)
    T isa Core.TypeofVararg && return (isdefined(T, :T) && standins_in(T.T, acc, depth + 1); acc)
    T = try CC.widenconst(T) catch; return acc end
    if T isa DataType
        k = standin_id(T)
        k != 0 && (push!(acc, k); return acc)
        for p in T.parameters
            p isa Type && standins_in(p, acc, depth + 1)
            p isa TypeVar && standins_in(p.ub, acc, depth + 1)
            p isa Core.TypeofVararg && isdefined(p, :T) && standins_in(p.T, acc, depth + 1)
        end
    elseif T isa Union
        standins_in(T.a, acc, depth + 1); standins_in(T.b, acc, depth + 1)
    elseif T isa UnionAll
        standins_in(T.body, acc, depth + 1)
    elseif T isa Core.TypeofVararg
        isdefined(T, :T) && standins_in(T.T, acc, depth + 1)
    end
    return acc
end
mentions_standin(@nospecialize(T)) = !isempty(standins_in(T))

# --- types: traits, contracts, rule 6 --------------------------------------------------------------------------------

istrait_type(@nospecialize(T)) = TW._trait_of(T) !== nothing
has_contract(@nospecialize(T)) = (u = Base.unwrap_unionall(T); u isa DataType && ccall(:jl_has_contract, Cint, (Any,), u) != 0)
is_operation_fn(@nospecialize(F)) = F isa DataType && F <: Function && isdefined(F.name, :singletonname) &&
    ccall(:jl_binding_open_operation_p, Cint, (Any, Any), F.name.module, F.name.singletonname) != 0

"""
Rule 6: a type built from concrete types, traits and the signature's variables, each parameter bound at every depth
(`Vector{Any}`, `Vector{Real}` are not). `top`: the argument's own type, where `Any` is an implicit variable.
A union of such parts counts (as traits §14's concrete parts do); a contract type (`IO`) counts as a trait.
"""
function rule6(@nospecialize(T), top::Bool = true, depth::Int = 0)
    depth > 10 && return true
    T isa TypeVar && return true                       # a variable: rule 7 decides
    T isa Type || return true                          # a value parameter (an Int, a Symbol)
    T === Any && return top
    T isa Core.TypeofVararg && return isdefined(T, :T) ? rule6(T.T, top, depth + 1) : top
    T isa Union && return all(t -> rule6(t, false, depth + 1), Base.uniontypes(T))
    if T isa UnionAll
        istrait_type(T) && return true                 # a trait with an open parameter: a variable
        return rule6(Base.unwrap_unionall(T), top, depth + 1)
    end
    T isa DataType || return false
    (istrait_type(T) || has_contract(T) || T <: Core.Dynamic || is_standin(T)) && return true
    T <: Type && return all(p -> rule6(p, false, depth + 1), T.parameters)
    isabstracttype(T) && return false
    return all(p -> rule6(p, false, depth + 1), T.parameters)
end

# --- the check signature ---------------------------------------------------------------------------------------------

"A variable of a method: a `where` variable, an untyped argument, or a trait's open parameter (implicit)."
mutable struct Var
    k::Int
    name::String
    kind::Symbol       # :trait (bounded by a trait), :open, :under (bounded by an abstract type that is no trait),
                       # :concrete, :count (a vararg's length), :contract (IO), :other
    bound::Any
    standin::Any
end

mutable struct SigBuild
    vars::Vector{Var}
    next::Int
    overrides::Dict{Int,Any}
    seeds::Vector{Tuple{Any,Any}}     # (place type, member type): a member of a trait at a stand-in, used at the place
    unhandled::Vector{String}
end
SigBuild(overrides = Dict{Int,Any}()) = SigBuild(Var[], 0, overrides, Tuple{Any,Any}[], String[])

function _newvar!(b::SigBuild, name, kind, @nospecialize(bound))
    b.next += 1
    k = b.next
    s = get(b.overrides, k, nothing)
    if s === nothing
        s = kind === :open ? Opaque{k} :
            kind === :under ? opaque_under(bound, k) :
            kind === :contract ? IOBuffer : bound
    end
    v = Var(k, string(name), kind, bound, s)
    push!(b.vars, v)
    return v
end

# the box of a trait, its open parameters at stand-ins (or boxes, where a parameter is bounded by a trait)
function _close_trait!(b::SigBuild, @nospecialize(X), label)
    while X isa UnionAll
        v = X.var
        ub = v.ub
        val = if istrait_type(ub)
            vv = _newvar!(b, "$(v.name) of $label", :trait, ub)
            Core.Dynamic{_close_trait!(b, ub, "$(v.name) of $label")}
        elseif ub === Any
            _newvar!(b, "$(v.name) of $label", :open, Any).standin
        elseif ub isa Type && isabstracttype(ub) && !has_free(ub)
            _newvar!(b, "$(v.name) of $label", :under, ub).standin
        elseif ub isa Type && Base.isdispatchelem(ub)
            ub
        else
            push!(b.unhandled, "parameter $(v.name) of $label bounded by $ub"); return nothing
        end
        val === nothing && return nothing
        X = try X{val} catch; push!(b.unhandled, "parameter $(v.name) of $label"); return nothing end
    end
    return X
end
has_free(@nospecialize(T)) = T isa Type && Base.has_free_typevars(T)

# a family member of trait instance `Xc` (whose parameters hold stand-ins), from the trait's declared members:
# a member type with one of its parameters replaced by the stand-in, that is a member of `Xc`
function family_member(@nospecialize(Xc))
    # the library's (FT-2): a family pattern in force too, not only the members the session has used
    LIBSTANDIN && isdefined(TW, :_family_member) && return TW._family_member(Xc)
    Xb = TW.bare(Xc)
    ps = (Base.unwrap_unionall(Xc)::DataType).parameters
    sis = Any[p for p in ps if p isa Type && mentions_standin(p)]
    isempty(sis) && return nothing
    for C in TW.members_of(Xb)
        C isa DataType || continue
        for (i, p) in enumerate(C.parameters)
            p isa Type || continue
            for s in sis
                q = Any[C.parameters...]; q[i] = s
                M = try C.name.wrapper{q...} catch; continue end
                (M isa DataType && Base.isdispatchelem(M) && M <: Xc) && return M
            end
        end
    end
    return nothing
end

# an argument's type at the check: the box at a trait, a stand-in at an implicit variable, a type under an abstract type
function _arg!(b::SigBuild, @nospecialize(p), label, depth::Int = 0)
    depth > 6 && return p
    p isa TypeVar && return p.ub   # (only where substitution failed)
    if p isa DataType && p <: Core.Dynamic
        return p
    end
    X = TW._box_trait(p)
    if X !== nothing
        vv = _newvar!(b, label, :trait, X)
        Xc = _close_trait!(b, X, label)
        Xc === nothing && return nothing
        D = try Core.Dynamic{Xc} catch; push!(b.unhandled, "box of $X"); return nothing end
        vv.standin = D
        M = family_member(Xc)
        M === nothing || push!(b.seeds, (Xc, M))
        return D
    end
    p === Any && return _newvar!(b, label, :open, Any).standin
    p isa Union && return Union{Any[_arg!(b, t, label, depth + 1) for t in Base.uniontypes(p)]...}
    if p isa UnionAll
        # an implicit variable of a family written bare (`Vector`, `Type`, `AbstractVector`): its variables at stand-ins
        v = p.var
        ub = v.ub
        kept = (Base.unwrap_unionall(p) isa DataType && (Base.unwrap_unionall(p)::DataType).name in KEPT_NAMES)
        val = (kept && istrait_type(ub)) ? (vv = _newvar!(b, label, :trait, ub); Xc = _close_trait!(b, ub, label);
                                            Xc === nothing ? nothing : (M = family_member(Xc); M === nothing || push!(b.seeds, (Xc, M)); vv.standin = Core.Dynamic{Xc}; Xc)) :
              istrait_type(ub) ? Core.Dynamic{_close_trait!(b, ub, label)} :
              ub === Any ? _newvar!(b, "$(v.name) of $label", :open, Any).standin :
              (ub isa Type && isabstracttype(ub) && !has_free(ub)) ? _newvar!(b, "$(v.name) of $label", :under, ub).standin :
              ub
        q = val === nothing ? nothing : try p{val} catch; nothing end
        q === nothing && (push!(b.unhandled, "$label: $p"); return nothing)
        return _arg!(b, q, label, depth + 1)
    end
    p isa DataType || return p
    Base.isdispatchelem(p) && return p
    has_contract(p) && return _newvar!(b, label, :contract, p).standin
    if p <: Tuple
        ps = Any[]
        for q in p.parameters
            q isa Core.TypeofVararg && (q = isdefined(q, :T) ? q.T : Any)
            push!(ps, _arg!(b, q, label, depth + 1))
        end
        any(x -> x === nothing, ps) && return nothing
        return Tuple{ps...}
    end
    if isabstracttype(p) && !has_free(p) && !(p <: Type)
        return _newvar!(b, label, :under, p).standin
    end
    return p          # an abstract type the tool keeps (a `Type{…}` with a free bound): the check runs at it
end

"""
    check_signature(m; overrides) -> (sig, build) or (nothing, build)

`m`'s signature for the check: `Dynamic{X}` at an argument at a trait `X`, its open parameters at stand-ins; an opaque
stand-in at each open variable (a `where` variable with no bound, an untyped argument, a family's parameter left
open); a fresh opaque type under `S` for a variable or an argument bounded by an abstract type `S` that is no trait;
`IOBuffer` for a contract type (`IO`); a vararg as one value. `overrides` replaces the stand-in of a variable (the
narrowing of a type test).
"""
function check_signature(m::Method; overrides = Dict{Int,Any}())
    b = SigBuild(overrides)
    sig = m.sig
    vars = TypeVar[]
    while sig isa UnionAll
        push!(vars, sig.var)
        sig = sig.body
    end
    ps = Any[(sig::DataType).parameters...]
    countvars = Set{TypeVar}()
    for p in ps
        p isa Core.TypeofVararg && isdefined(p, :N) && p.N isa TypeVar && push!(countvars, p.N)
        _countvars!(countvars, p)
    end
    keptvars = Set{TypeVar}()
    for p in ps; _keptvars!(keptvars, p); end
    vals = Any[]
    for (j, v) in enumerate(vars)
        ub = v.ub
        for i in 1:length(vals)
            ub = ub isa Type || ub isa TypeVar ? TW._substv(ub, vars[i], vals[i]) : ub
        end
        val = if v in countvars
            _newvar!(b, v.name, :count, 1).standin
        elseif v in keptvars && istrait_type(ub)
            # the parameter of a kept form (`c::Dynamic{<:Column{T}}`): the trait itself, its parameters at stand-ins
            vv = _newvar!(b, v.name, :trait, ub)
            Xc = _close_trait!(b, ub, string(v.name))
            Xc === nothing ? nothing : (M = family_member(Xc); M === nothing || push!(b.seeds, (Xc, M)); vv.standin = Core.Dynamic{Xc}; Xc)
        elseif istrait_type(ub)
            vv = _newvar!(b, v.name, :trait, ub)
            Xc = _close_trait!(b, ub, string(v.name))
            Xc === nothing ? nothing : (M = family_member(Xc); M === nothing || push!(b.seeds, (Xc, M)); vv.standin = Core.Dynamic{Xc})
        elseif ub === Any
            _newvar!(b, v.name, :open, Any).standin
        elseif ub isa Type && Base.isdispatchelem(ub)
            _newvar!(b, v.name, :concrete, ub).standin
        elseif ub isa Type && has_contract(ub)
            _newvar!(b, v.name, :contract, ub).standin
        elseif ub isa Type && isabstracttype(ub) && !has_free(ub)
            _newvar!(b, v.name, :under, ub).standin
        elseif ub isa Union && all(Base.isdispatchelem, Base.uniontypes(ub))
            _newvar!(b, v.name, :concrete, ub).standin
        elseif ub isa Type && !has_free(ub)
            # a family as a bound (`T <: AbstractVector{S}`, `T <: Tuple`): an argument built from it
            vv = _newvar!(b, v.name, :under, ub)
            vv.standin = _arg!(b, ub, string(v.name))
            vv.standin
        else
            push!(b.unhandled, "variable $(v.name) <: $ub"); nothing
        end
        val === nothing && return nothing, b
        push!(vals, val)
    end
    out = Any[]
    for (i, p) in enumerate(ps)
        for k in 1:length(vals)
            p = TW._substv(p, vars[k], vals[k])
        end
        if i == 1
            push!(out, p); continue
        end
        label = "arg $(i - 1)"
        if p isa Core.TypeofVararg
            p = isdefined(p, :T) ? p.T : Any
            label *= " (vararg)"
        end
        q = _arg!(b, p, label)
        q === nothing && return nothing, b
        push!(out, q)
    end
    S = try Tuple{out...} catch; push!(b.unhandled, "the tuple"); nothing end
    (S === nothing || Base.has_free_typevars(S)) && return nothing, b
    return S, b
end
# an operation's forwarder that `@trait` defines: an argument at a kept form with its trait open, `Dynamic{<:X}`
function _is_kept_family(@nospecialize(p))
    p isa TypeVar && (p = p.ub)
    p isa UnionAll || return false
    u = Base.unwrap_unionall(p)
    return u isa DataType && u.name in KEPT_NAMES
end
const KEPT_NAMES = (Base.unwrap_unionall(Core.Dynamic).name, Base.unwrap_unionall(TW.Compiled).name)
function _keptvars!(acc, @nospecialize(p), depth = 0)
    depth > 6 && return
    if p isa DataType
        p.name in KEPT_NAMES && !isempty(p.parameters) && p.parameters[1] isa TypeVar && push!(acc, p.parameters[1])
        for q in p.parameters; _keptvars!(acc, q, depth + 1); end
    elseif p isa Union
        _keptvars!(acc, p.a, depth + 1); _keptvars!(acc, p.b, depth + 1)
    elseif p isa UnionAll
        _keptvars!(acc, p.body, depth + 1)
    elseif p isa Core.TypeofVararg && isdefined(p, :T)
        _keptvars!(acc, p.T, depth + 1)
    end
end
function _countvars!(acc, @nospecialize(p), depth = 0)
    depth > 6 && return
    if p isa Core.TypeofVararg
        isdefined(p, :N) && p.N isa TypeVar && push!(acc, p.N)
        isdefined(p, :T) && _countvars!(acc, p.T, depth + 1)
    elseif p isa DataType
        for q in p.parameters; _countvars!(acc, q, depth + 1); end
    elseif p isa Union
        _countvars!(acc, p.a, depth + 1); _countvars!(acc, p.b, depth + 1)
    end
end

# --- the entry: the method's call, with the stand-in members used at their places --------------------------------------

# A stand-in member of a trait at an open parameter, used where a value of the trait is kept (a field `Vector{Column}`):
# the closed check counts a set's members by use, so without one, a place typed by the set has no member at a cell
# type the package never saw, and the code after a call there is dead (rule 16, not built). One per trait with an open
# parameter in scope, at the stand-ins 1001, 1002, …
const EXIST_SEEDS = Tuple{Any,Any}[]      # (place type, member type)
const EXIST_NAMES = Dict{Int,String}()

function existential_seeds!(traits)
    k = 1000
    for X in traits
        X isa UnionAll || continue
        b = SigBuild()
        b.next = k
        Xc = _close_trait!(b, X, string(nameof(Base.unwrap_unionall(X).name.wrapper)))
        k = max(k, b.next)
        Xc === nothing && continue
        M = family_member(Xc)
        M === nothing && continue
        push!(EXIST_SEEDS, (X, M))
        for v in b.vars
            EXIST_NAMES[v.k] = "the open parameter $(v.name) at a place typed $(X)"
        end
    end
    return EXIST_SEEDS
end

const SINKS = IdDict{Any,Any}()
sink(@nospecialize(P)) = get!(() -> Vector{P}(), SINKS, P)

const ENTRY_N = Ref(0)
"The entry the check reads: plants each seed at its place, then calls the method at its check signature."
function make_entry(@nospecialize(sig), seeds)
    ENTRY_N[] += 1
    name = Symbol("entry_", ENTRY_N[])
    ps = (sig::DataType).parameters
    F = ps[1]
    fx = F isa DataType && isdefined(F, :instance) ? F.instance :
         (F isa DataType && F <: Type && length(F.parameters) == 1) ? F.parameters[1] : nothing
    fx === nothing && return nothing
    args = [Symbol("a", i) for i in 2:length(ps)]
    sargs = [Symbol("s", i) for i in 1:length(seeds)]
    body = Expr(:block)
    for (i, (P, M)) in enumerate(seeds)
        push!(body.args, :(push!($(sink(P)), $(sargs[i]))))
    end
    # (not inlined into the entry: a fault in the method's code is then named by the method)
    push!(body.args, :(@noinline $(fx)($(args...))))
    sigex = vcat([:($(sargs[i])::$(seeds[i][2])) for i in 1:length(seeds)], [:($(args[i - 1])::$(ps[i])) for i in 2:length(ps)])
    Core.eval(@__MODULE__, :(@noinline function $name($(sigex...)); $body; end))
    f = Base.invokelatest(getglobal, @__MODULE__, name)
    return Tuple{typeof(f), Any[s[2] for s in seeds]..., ps[2:end]...}
end

# --- the closed check: verdict, refusals by variable, "no method" statements -----------------------------------------

struct Closed
    closed::Bool
    session::Bool
    nrefusals::Int
    nsession::Int
    result::Any
    refusals_by::Dict{Int,Vector{String}}      # variable => its refusals; 0: no variable's
    nomethods::Vector{Tuple{Int,String}}       # (variable or 0, the call)
    error::String
end

function closed_check(@nospecialize(esig), @nospecialize(msig))
    try
        r = TW.fully_typed_by_type(esig)
        base = TW._build_base()
        # the kept check's key: (signature, Base, package) since FT-1; (signature, Base) before
        keep = get(TW._CHECKS_KEPT, (esig, base, false), get(TW._CHECKS_KEPT, (esig, base), nothing))
        world = Base.get_world_counter()
        by = Dict{Int,Vector{String}}()
        nms = Tuple{Int,String}[]
        ms = Base._methods_by_ftype(esig, 1, world)
        if keep !== nothing && ms isa Vector && length(ms) == 1
            mi = CC.specialize_method(ms[1])
            mms = Base._methods_by_ftype(msig, 1, world)
            own_mi = (mms isa Vector && length(mms) == 1) ? CC.specialize_method(mms[1]) : nothing
            errors, parents = TW._with_build_settings(() -> CC.closed_check(Any[mi], world, base; keep))
            V = CC.TrimVerifier
            for (warn, e) in errors
                warn && continue
                e isa V.CallMissing || (push!(get!(Vector{String}, by, 0), sprint(show, e)); continue)
                txt = first(replace(sprint(io -> V.verify_print_stmt(io, e.codeinfo, e.sptypes, e.stmtidx)), "\n" => " "), 300)
                hm = CC.get_ci_mi(e.codeinst).def
                txt = string(txt, " [in ", hm isa Method ? string(hm.module, ".", hm.name) : "toplevel", "]")
                push!(get!(Vector{String}, by, _attribute(e, parents, txt, mi, own_mi)), txt)
            end
            append!(nms, _nomethod_census(mi, keep, parents, world))
        end
        TW._CHECKS_KEPT |> empty!
        return Closed(isfullytyped(r), isfullytyped(r; session = true), length(r.refusals), length(r.session_sites), r.result, by, nms, "")
    catch err
        TW._CHECKS_KEPT |> empty!
        return Closed(false, false, -1, -1, Any, Dict{Int,Vector{String}}(), Tuple{Int,String}[], first(sprint(showerror, err), 300))
    end
end

# a refusal's variable: the stand-in its statement names; else the nearest instance above it that holds one, below the
# entry and the checked method's own instance; else 0
function _attribute(e, parents, txt, entry_mi, own_mi)
    for m in eachmatch(r"Opaque\{(\d+)\}|OpaqueUnder_(\d+)_", txt)
        return parse(Int, something(m.captures[1], m.captures[2]))
    end
    ci = e.codeinst
    seen = IdSet{Any}()
    while !(ci in seen)
        push!(seen, ci)
        mi = CC.get_ci_mi(ci)
        up = get(parents, ci, nothing)
        (mi === own_mi || mi === entry_mi) && break
        ks = standins_in(mi.specTypes)
        # an instance below the checked method's own that holds one variable's stand-in names it
        length(ks) == 1 && return first(ks)
        up === nothing && break
        ci = up[1]
    end
    return 0
end

# rule 15: the statements `Core.throw_methoderror(f, args…)` where no method applies at the types known (the plan's §10)
function _nomethod_census(mi, keep, parents, world)
    cis = IdSet{Core.CodeInstance}()
    for (k, v) in parents
        push!(cis, k); push!(cis, v[1])
    end
    if isdefined(mi, :cache)
        ci = mi.cache
        while true
            ci.owner === keep && push!(cis, ci)
            isdefined(ci, :next) || break
            ci = ci.next
        end
    end
    out = Tuple{Int,String}[]
    for ci in cis
        inf = ci.inferred
        src = inf isa Core.CodeInfo ? inf : inf isa String ? (try Base._uncompressed_ir(ci, inf) catch; nothing end) : nothing
        src isa Core.CodeInfo || continue
        m = CC.get_ci_mi(ci)
        spt = CC.sptypes_from_meth_instance(m)
        for st in src.code
            Meta.isexpr(st, :(=)) && (st = st.args[2])
            Meta.isexpr(st, :call) || continue
            fT = try CC.argextype(st.args[1], src, spt) catch; continue end
            (fT isa Core.Const && fT.val === Core.throw_methoderror) || continue
            ts = Any[_argT(a, src, spt, m) for a in st.args[2:end]]
            tt = try Tuple{ts...} catch; continue end
            got = try Base._methods_by_ftype(tt, -1, world) catch; nothing end
            (got isa Vector && isempty(got)) || continue
            ks = standins_in(tt)
            where_ = m.def isa Method ? string(m.def.module, ".", m.def.name) : "toplevel"
            push!(out, (isempty(ks) ? 0 : minimum(ks), first(string(where_, ": ", tt), 240)))
        end
    end
    return unique(out)
end
function _argT(@nospecialize(a), src, spt, mi)
    if a isa Core.Argument && src.slottypes === nothing && mi.def isa Method
        ps = Any[(Base.unwrap_unionall(mi.specTypes)::DataType).parameters...]
        n = Int(mi.def.nargs)
        mi.def.isva && (ps = Any[ps[1:n-1]..., Tuple{ps[n:end]...}])
        return a.n <= length(ps) ? ps[a.n] : Any
    end
    return CC.widenconst(CC.argextype(a, src, spt))
end

# --- the walk at the stand-ins (plain inference, unoptimized) --------------------------------------------------------

struct Finding
    kind::Symbol        # :test, :assert, :predicate, :hasmethod, :generated, :nomethod, :call
    k::Int              # the variable (0: none)
    own::Bool           # in the package's own code
    what::String
    narrow::Any         # for a test: the type the variable is narrowed to in the branch, or nothing
    class::Symbol       # for :call: :own, :builtin, :operation, :owneronly, :declared, :trait, :container, :fallback
end

const PREDICATES = Set{Any}([isbitstype, isconcretetype, isprimitivetype, ismutabletype, Base.isstructtype,
    Base.allocatedinline, Base.datatype_pointerfree, Base.isbitsunion, isabstracttype, Base.issingletontype])
const BY_METHODS = Set{Any}([hasmethod, applicable, Core._hasmethod, Base.which])

within(m::Module, root::Module) = TW._within_module(m, root)

function walk(@nospecialize(sig), root::Module; bound::Int = 250)
    world = Base.get_world_counter()
    out = Finding[]
    queue = Any[sig]
    seen = Set{Any}()
    nread = 0
    while !isempty(queue) && length(seen) < bound
        T = popfirst!(queue)
        T in seen && continue
        push!(seen, T)
        ms = Base._methods_by_ftype(T, 1, world)
        (ms isa Vector && length(ms) == 1) || continue
        match = ms[1]::Core.MethodMatch
        m = match.method
        own = within(m.module, root) && !startswith(string(m.name), "entry_")
        if isdefined(m, :generator) && mentions_standin(T)
            push!(out, Finding(:generated, minimum(standins_in(T)), own, string(m.module, ".", m.name, " at ", first(string(T), 160)), nothing, :none))
            continue
        end
        mi = try CC.specialize_method(match) catch; continue end
        src = try
            ct = Base.code_typed_by_type(T; optimize = false, world)
            length(ct) == 1 ? ct[1].first : nothing
        catch
            nothing
        end
        src isa Core.CodeInfo || continue
        nread += 1
        spt = CC.sptypes_from_meth_instance(mi)
        loc = string(m.module, ".", m.name, " (", basename(string(m.file)), ":", m.line, ")")
        for (i, st) in enumerate(src.code)
            Meta.isexpr(st, :(=)) && (st = st.args[2])
            Meta.isexpr(st, :call) || continue
            fT = try CC.argextype(st.args[1], src, spt) catch; continue end
            f = fT isa Core.Const ? fT.val : (fT isa DataType && isdefined(fT, :instance)) ? fT.instance : nothing
            f === nothing && continue
            ats = Any[try CC.argextype(a, src, spt) catch; Any end for a in st.args[2:end]]
            wts = Any[CC.widenconst(a) for a in ats]
            rt = src.ssavaluetypes isa Vector ? src.ssavaluetypes[i] : Any
            ks = Set{Int}()
            for a in ats; standins_in(a, ks); end
            if f isa Core.Builtin
                isempty(ks) || _builtin_test!(out, f, ats, wts, rt, ks, own, loc)
                continue
            end
            isempty(ks) && !own && continue
            if f in BY_METHODS && !isempty(ks)
                push!(out, Finding(:hasmethod, minimum(ks), own, string(f, " in ", loc), nothing, :none)); continue
            end
            if f in PREDICATES && !isempty(ks)
                push!(out, Finding(:predicate, minimum(ks), own, string(f, " on ", first(string(ats), 120), " in ", loc), nothing, :none)); continue
            end
            tt = try Tuple{typeof(f), wts...} catch; continue end
            got = try Base._methods_by_ftype(tt, 4, world) catch; nothing end
            if got isa Vector && isempty(got)
                push!(out, Finding(:nomethod, isempty(ks) ? 0 : minimum(ks), own, string(first(string(tt), 200), " in ", loc), nothing, :none))
                continue
            end
            if own && !isempty(ks)
                cls = _callee_class(f, tt, got, wts, root)
                push!(out, Finding(:call, minimum(ks), own, string(_fname(f), " in ", loc), nothing, cls))
            end
            if got isa Vector && length(got) == 1 && Base.isdispatchtuple(tt)
                callee = (got[1]::Core.MethodMatch).method
                (within(callee.module, root) || !isempty(ks)) && push!(queue, tt)
            end
        end
    end
    return out, nread, length(queue) > 0 && length(seen) >= bound
end
_fname(@nospecialize(f)) = f isa Function ? string(parentmodule(f), ".", nameof(f)) : string(f)

# a type test on a stand-in, decided by inference: which variable, and to what the branch narrows it
function _builtin_test!(out, f, ats, wts, rt, ks, own, loc)
    if f === typeassert && length(ats) == 2 && ats[2] isa Core.Const && rt === Union{}
        k = standin_id(wts[1])
        k != 0 && push!(out, Finding(:assert, k, own, string("::", ats[2].val, " in ", loc), ats[2].val, :none))
        return
    end
    rt isa Core.Const && rt.val isa Bool || return
    if f === isa && length(ats) == 2 && ats[2] isa Core.Const && ats[2].val isa Type
        X, S = wts[1], ats[2].val
        k = standin_id(X)
        if k != 0
            push!(out, Finding(:test, k, own, string("isa(", X, ", ", S, ") in ", loc), S, :none))
        elseif _depends(X, S)
            push!(out, Finding(:test, minimum(ks), own, string("isa(", X, ", ", S, ") in ", loc), nothing, :none))
        end
    elseif f === (<:) && length(ats) == 2 && ats[1] isa Core.Const && ats[2] isa Core.Const && ats[1].val isa Type
        A, B = ats[1].val, ats[2].val
        k = standin_id(A)
        k != 0 && return push!(out, Finding(:test, k, own, string(A, " <: ", B, " in ", loc), B, :none))
        _depends(A, B) && push!(out, Finding(:test, minimum(ks), own, string(A, " <: ", B, " in ", loc), nothing, :none))
    elseif f === (===) && length(ats) == 2
        for (a, b) in ((ats[1], ats[2]), (ats[2], ats[1]))
            if a isa Core.Const && a.val isa Type && standin_id(a.val) != 0 && b isa Core.Const && b.val isa Type
                return push!(out, Finding(:test, standin_id(a.val), own, string(a.val, " === ", b.val, " in ", loc), b.val, :none))
            end
            k = standin_id(CC.widenconst(a))
            if k != 0 && !(a isa Core.Const)
                bt = b isa Core.Const ? typeof(b.val) : CC.widenconst(b)
                standin_id(bt) != 0 && continue
                return push!(out, Finding(:test, k, own, string("x::", CC.widenconst(a), " === a ", bt, " in ", loc),
                                          Base.isdispatchelem(bt) ? bt : nothing, :none))
            end
        end
    end
end
# whether a test of a type that holds stand-ins depends on them: not for every instantiation, and not for none
function _depends(@nospecialize(X), @nospecialize(S))
    G = _generalize(X)
    G === nothing && return true
    (G <: S) && return false
    typeintersect(G, S) === Union{} && return false
    return true
end
function _generalize(@nospecialize(X))
    vs = TypeVar[]
    body = _gen(X, vs, Dict{Any,TypeVar}())
    body === nothing && return nothing
    for v in reverse(vs); body = UnionAll(v, body); end
    return body
end
function _gen(@nospecialize(T), vs, map, depth = 0)
    depth > 8 && return T
    if T isa DataType
        k = standin_id(T)
        if k != 0
            return get!(map, T) do
                u = get(LIBSTANDIN ? TW._UNDER_OF : UNDER_OF, T, nothing)
                v = TypeVar(Symbol("V", k), u === nothing ? Any : u[1]); push!(vs, v); v
            end
        end
        isempty(T.parameters) && return T
        ps = Any[p isa Type ? _gen(p, vs, map, depth + 1) : p for p in T.parameters]
        any(x -> x === nothing, ps) && return nothing
        return try T.name.wrapper{ps...} catch; nothing end
    elseif T isa Union
        a = _gen(T.a, vs, map, depth + 1); b = _gen(T.b, vs, map, depth + 1)
        (a === nothing || b === nothing) && return nothing
        return Union{a, b}
    end
    return T
end

# the kind of function a call that takes an open value goes to (the plan's §3.4)
function _callee_class(@nospecialize(f), @nospecialize(tt), got, wts, root)
    F = typeof(f)
    m1 = got isa Vector && length(got) == 1 ? (got[1]::Core.MethodMatch).method : nothing
    m1 !== nothing && within(m1.module, root) && return :own
    is_operation_fn(F) && return :operation
    CC.is_owner_only(F) && return :owneronly
    es = TW._entries(f)
    for e in es
        tt <: (e::Core.SimpleVector)[1] && return :declared
    end
    if m1 !== nothing
        s = Base.unwrap_unionall(m1.sig)
        if s isa DataType && any(p -> istrait_type(p isa TypeVar ? p.ub : p), s.parameters[2:end])
            return :trait
        end
    end
    # a container that holds an open value among the arguments: Base's container function (rule 14, "rests on Base's
    # `push!`"), also where the element itself is passed; an open value alone: a fallback (rule 13's fault)
    any(w -> !is_standin(w) && !(w isa DataType && w <: Core.Dynamic) && mentions_standin(w), wts) && return :container
    return :fallback
end

# --- declared? (rules 5, 6) ------------------------------------------------------------------------------------------

written_result(m::Method) = isdefined(m, :declared_result) && (m.declared_result isa Type || m.declared_result isa TypeVar)

function declared_entry(m::Method)
    u = Base.unwrap_unionall(m.sig)
    (u isa DataType && !isempty(u.parameters)) || return nothing
    F = u.parameters[1]
    (F isa DataType && isdefined(F, :instance)) || return nothing
    for d in TW.declared_signatures(F.instance)
        m.sig <: d.sig && return d
    end
    return nothing
end

"Rule 6 over the method's signature as written: the arguments and the `where` variables' bounds."
function sig_rule6(m::Method)
    bad = String[]
    sig = m.sig
    while sig isa UnionAll
        v = sig.var
        ub = v.ub
        if !(ub === Any || istrait_type(ub) || rule6(ub, true))
            push!(bad, string(v.name, " <: ", ub))
        end
        sig = sig.body
    end
    for (i, p) in enumerate((sig::DataType).parameters)
        i == 1 && continue
        rule6(p, true) || push!(bad, string("arg ", i - 1, "::", p))
    end
    return bad
end

"The class of a result for rule 6 at the check: stand-ins are its variables, boxes and traits count."
function result_class(@nospecialize(rt))
    rt === Union{} && return :throws
    rt isa Type || return :abstract
    rule6(rt, false) && return :concrete
    return :abstract
end

# declared by the definition itself: a trait's operation (its contract declares it, `cell(c::Column{T}, i::Int)::T`), a
# struct's default constructors (the design's §3.3: "A struct's definition declares its default constructors")
function declared_by_definition(m::Method)
    u = Base.unwrap_unionall(m.sig)
    (u isa DataType && !isempty(u.parameters)) || return nothing
    F = u.parameters[1]
    is_operation_fn(F) && return :contract
    is_default_ctor(m) && return :struct
    return nothing
end
function is_default_ctor(m::Method)
    u = Base.unwrap_unionall(m.sig)
    (u isa DataType && !isempty(u.parameters)) || return false
    F = u.parameters[1]
    (F isa DataType && F <: Type && length(F.parameters) == 1) || return false
    T = Base.unwrap_unionall(F.parameters[1])
    (T isa DataType && !isabstracttype(T) && isstructtype(T) && T.name.module === m.module) || return false
    n = length(u.parameters) - 1
    n == fieldcount(T) || return false
    args = u.parameters[2:end]
    all(a -> a === Any, args) && return true
    ft = Base.unwrap_unionall(T.name.wrapper)
    return all(i -> args[i] == fieldtype(ft, i) || args[i] isa TypeVar, 1:n) && m.line == m.line
end

# --- one method -------------------------------------------------------------------------------------------------------

struct Row
    method::Method
    surface::Symbol          # :public (its function public in the package), :foreign (another package's function), :internal
    declared::Symbol         # :declared, :implicit, :none
    why_not::String          # for :none: the result not written, the arguments not rule 6
    vars::Vector{Var}
    var_verdict::Dict{Int,Symbol}     # :bounded, :parametric, :fault
    var_faults::Dict{Int,Vector{String}}
    var_strict::Dict{Int,Vector{String}}   # calls to a fallback at an open value (the boundary's reading)
    sig::Any
    closed::Union{Nothing,Closed}
    result_class::Symbol
    crossing::Bool
    tests_own::Int
    tests_julia::Int
    narrowed::Vector{String}
    unhandled::String
    vacuous::Vector{String}  # boxes with no member at the stand-ins
    calls::Dict{Symbol,Int}
    nomethods_walk::Int
    walk_capped::Bool
end

function audit_method(m::Method, root::Module, surface::Symbol; walkbound = 250)
    # rule 5: declared by an entry, or implicitly by a written result over a rule 6 signature
    d = declared_entry(m)
    bad = sig_rule6(m)
    bydef = declared_by_definition(m)
    declared, why = if d !== nothing
        :declared, ""
    elseif bydef !== nothing
        bydef, ""
    elseif written_result(m) && isempty(bad)
        :implicit, ""
    else
        :none, join(vcat(written_result(m) ? String[] : ["result not written"], bad), "; ")
    end
    # Julia's untyped default constructor (`T(a, b)` calling `convert`): the struct's definition declares the typed one;
    # this one is listed apart and not counted with the package's methods
    if surface !== :internal && is_default_ctor(m) && all(a -> a === Any, (Base.unwrap_unionall(m.sig)::DataType).parameters[2:end])
        surface = :default
    end
    sig, b = try
        check_signature(m)
    catch err
        b0 = SigBuild(); push!(b0.unhandled, first(sprint(showerror, err), 120)); (nothing, b0)
    end
    rowvars = b.vars
    verdict = Dict{Int,Symbol}(); faults = Dict{Int,Vector{String}}(); strict = Dict{Int,Vector{String}}()
    for v in rowvars
        verdict[v.k] = v.kind === :trait ? :bounded : v.kind in (:concrete, :count, :contract) ? :none : :parametric
    end
    if sig === nothing
        return Row(m, surface, declared, why, rowvars, verdict, faults, strict, nothing, nothing, :unknown, false, 0, 0, String[],
                   join(b.unhandled, "; "), String[], Dict{Symbol,Int}(), 0, false)
    end
    seeds = vcat(EXIST_SEEDS, b.seeds)
    vac = String[]
    for v in rowvars
        if v.kind === :trait && v.standin isa DataType && v.standin <: Core.Dynamic
            Xc = v.standin.parameters[1]
            mentions_standin(Xc) && family_member(Xc) === nothing && push!(vac, string(Xc))
        end
    end
    esig = make_entry(sig, seeds)
    c = esig === nothing ? nothing : closed_check(esig, sig)
    nm_walk = 0; tests_own = 0; tests_julia = 0; narrowed = String[]; calls = Dict{Symbol,Int}()
    addf(k, s) = (k == 0 ? nothing : push!(get!(Vector{String}, faults, k), s))
    if c !== nothing
        for (k, rs) in c.refusals_by, r in rs
            k == 0 || addf(k, "refusal: " * r)
        end
        for (k, s) in c.nomethods
            k == 0 || addf(k, "no method: " * s)
        end
    end
    fs, nread, capped = walk(sig, root; bound = walkbound)
    tests = Finding[]
    for x in fs
        if x.kind in (:test, :assert)
            x.own ? (tests_own += 1; push!(tests, x)) : (tests_julia += 1)
        elseif x.kind === :hasmethod || x.kind === :generated
            addf(x.k, string(x.kind, ": ", x.what))
        elseif x.kind === :nomethod
            nm_walk += 1
            x.k == 0 || addf(x.k, "no method (walk): " * x.what)
        elseif x.kind === :call
            calls[x.class] = get(calls, x.class, 0) + 1
            x.class === :fallback && push!(get!(Vector{String}, strict, x.k), x.what)
        end
    end
    # rule 7: a type test narrows the stand-in, branch by branch: the branch where the test holds is checked again with
    # the variable at a fresh opaque type under the tested type (or that type, where it is concrete)
    done = Set{Tuple{Int,Any}}()
    for x in tests
        (x.narrow === nothing || x.k == 0 || x.k > 1000) && continue
        (x.k, x.narrow) in done && continue
        push!(done, (x.k, x.narrow))
        N = x.narrow
        v = findfirst(w -> w.k == x.k, rowvars)
        v === nothing && continue
        ub = rowvars[v].bound
        N2 = ub isa Type && ub !== Any ? typeintersect(N, ub) : N
        val = N2 === Union{} ? nothing :
              (N2 isa Type && Base.isdispatchelem(N2)) ? N2 :
              istrait_type(N2) ? nothing :
              (N2 isa DataType && isabstracttype(N2) && !has_free(N2)) ? opaque_under(N2, x.k) : nothing
        if val === nothing
            push!(narrowed, string(x.what, ": not followed (", N2, ")"))
            continue
        end
        sig2, b2 = check_signature(m; overrides = Dict(x.k => val))
        sig2 === nothing && (push!(narrowed, string(x.what, ": no signature")); continue)
        esig2 = make_entry(sig2, vcat(EXIST_SEEDS, b2.seeds))
        c2 = esig2 === nothing ? nothing : closed_check(esig2, sig2)
        fs2, _, _ = walk(sig2, root; bound = walkbound)
        n = 0
        if c2 !== nothing
            for (k, rs) in c2.refusals_by, r in rs
                k == x.k && (addf(x.k, "in the branch $(x.what): refusal: " * r); n += 1)
            end
            for (k, s) in c2.nomethods
                k == x.k && (addf(x.k, "in the branch $(x.what): no method: " * s); n += 1)
            end
        end
        for y in fs2
            y.k == x.k || continue
            if y.kind in (:nomethod, :hasmethod, :generated)
                addf(x.k, "in the branch $(x.what): $(y.kind): $(y.what)"); n += 1
            end
        end
        push!(narrowed, string(x.what, " → ", val, ": ", n, " fault", n == 1 ? "" : "s"))
    end
    for (k, fl) in faults
        haskey(verdict, k) && verdict[k] === :parametric && !isempty(fl) && (verdict[k] = :fault)
    end
    rc = c === nothing ? :unknown : result_class(c.result)
    crossing = surface !== :internal && rc in (:abstract,) && declared === :none && !written_result(m)
    return Row(m, surface, declared, why, rowvars, verdict, faults, strict, sig, c, rc, crossing, tests_own, tests_julia,
               narrowed, join(b.unhandled, "; "), vac, calls, nm_walk, capped)
end

# --- a package's methods ---------------------------------------------------------------------------------------------

function modules_of(root::Module)
    out = Module[root]
    for n in names(root; all = true, imported = false)
        isdefined(root, n) || continue
        x = try getglobal(root, n) catch; continue end
        if x isa Module && x !== root && parentmodule(x) === root
            append!(out, modules_of(x))
        end
    end
    return unique(out)
end

"The traits defined in the loaded modules (for the stand-in members at their open parameters)."
function loaded_traits()
    out = Any[]
    for M in Base.loaded_modules_array(), N in modules_of(M)
        for n in names(N; all = true)
            isdefined(N, n) || continue
            x = try getglobal(N, n) catch; continue end
            x isa Type || continue
            TW.istrait(x) || continue
            u = Base.unwrap_unionall(x)
            (u isa DataType && u.name.module === N && u.name.wrapper === x) || continue
            any(y -> y === x, out) || push!(out, x)
        end
    end
    return out
end

"""
    package_methods(root) -> Vector{Tuple{Method, Symbol}}

Every method defined in `root` or a submodule: `:public` where its function (or constructor's type) is owned in the
package and exported or `public` by a module of it; `:foreign` where the function is another package's
(`Base.show(::IO, ::MyType)`); `:internal` otherwise.
"""
function package_methods(root::Module)
    mods = modules_of(root)
    public = Set{Any}()
    fns = IdDict{Any,Nothing}()
    for M in mods, n in names(M; all = true)
        isdefined(M, n) || continue
        x = try getglobal(M, n) catch; continue end
        (x isa Function || x isa Type) || continue
        x isa Module && continue
        Base.ispublic(M, n) && push!(public, x)
        fns[x] = nothing
    end
    out = Tuple{Method,Symbol}[]
    seen = Set{Method}()
    # every method whose module is in the package: of its own functions and of others'
    Base.visit(Core.methodtable) do m
        m isa Method || return
        within(m.module, root) || return
        m in seen && return
        push!(seen, m)
        u = Base.unwrap_unionall(m.sig)
        (u isa DataType && !isempty(u.parameters)) || return
        F = u.parameters[1]
        f = F isa DataType && isdefined(F, :instance) ? F.instance :
            (F isa DataType && F <: Type && length(F.parameters) == 1) ? F.parameters[1] : nothing
        fmod = f isa Function ? parentmodule(f) : f isa Type ? (b = Base.unwrap_unionall(f); b isa DataType ? b.name.module : nothing) : nothing
        startswith(string(m.name), "#") && return            # closures and generated helpers
        # a keyword body, a closure: its function's name starts with `#` (a function's type is named `#f`, its name `f`)
        F isa DataType && F <: Function && isdefined(F.name, :singletonname) && startswith(string(F.name.singletonname), "#") && return
        # the library's machinery: methods its macros define (forwarders at `Dynamic{<:X}`, `implements`), functions of
        # the library or of Core
        if (fmod !== nothing && (within(fmod, TW) || fmod === Core)) || occursin("TraitWorld/src", string(m.file)) ||
           (is_operation_fn(F) && any(p -> _is_kept_family(p), u.parameters[2:end]))
            push!(out, (m, :machinery)); return
        end
        kind = fmod === nothing ? :internal : !within(fmod, root) ? :foreign :
               (any(y -> y === f || (f isa Type && y isa Type && Base.unwrap_unionall(y) isa DataType &&
                     Base.unwrap_unionall(f) isa DataType && (Base.unwrap_unionall(y)::DataType).name === (Base.unwrap_unionall(f)::DataType).name), public) ? :public : :internal)
        push!(out, (m, kind))
    end
    # (kwcall's methods are the keyword forms of methods already listed)
    filter!(x -> !(Base.unwrap_unionall(x[1].sig).parameters[1] === typeof(Core.kwcall)), out)
    sort!(out; by = x -> (string(x[1].file), x[1].line))
    return out
end

# --- coverage: the methods the package's tests never compile (item 4) ------------------------------------------------

"LCOV tracefile → file => line => count."
function read_lcov(path)
    cov = Dict{String,Dict{Int,Int}}()
    isfile(path) || return cov
    cur = nothing
    for l in eachline(path)
        if startswith(l, "SF:")
            cur = get!(Dict{Int,Int}, cov, realpath_or(l[4:end]))
        elseif startswith(l, "DA:") && cur !== nothing
            a, b = split(l[4:end], ",")[1:2]
            ln = parse(Int, a); n = parse(Int, b)
            cur[ln] = get(cur, ln, 0) + n
        end
    end
    return cov
end
realpath_or(p) = try realpath(p) catch; p end

"""Whether a line of the method's body ran under the tests: the lines from its own to the next method's in the file. A
method never compiled has no line in the tracefile, a method compiled and not run lines of count 0: both are `false`."""
function ran(m::Method, cov, starts::Dict{String,Vector{Int}})
    isempty(cov) && return missing
    f = realpath_or(string(m.file))
    c = get(cov, f, nothing)
    c === nothing && return false
    ls = get(starts, f, Int[])
    nxt = something(findfirst(>(m.line), ls), 0)
    hi = nxt == 0 ? typemax(Int) : ls[nxt] - 1
    for (ln, n) in c
        (m.line <= ln <= hi) && n > 0 && return true
    end
    return false
end

# --- the report -------------------------------------------------------------------------------------------------------

function sigstr(m::Method)
    s = sprint(show, m)
    s = replace(s, r" @ .*$" => "")
    return first(s, 200)
end

function write_rows(io, rows::Vector{Row}, cov)
    starts = Dict{String,Vector{Int}}()
    for r in rows
        push!(get!(Vector{Int}, starts, realpath_or(string(r.method.file))), r.method.line)
    end
    foreach(sort!, values(starts))
    println(io, join(["method", "file:line", "surface", "declared", "why_not", "vars", "open_vars_fault", "strict_fallbacks",
                      "closed", "session", "refusals", "refusals_at_standin", "nomethod_closed", "nomethod_walk", "result",
                      "result_class", "crossing", "tests_own", "tests_julia", "narrowed", "vacuous", "calls", "tests_ran",
                      "unhandled", "nomethods", "open_traits", "refusal_list", "error", "path", "line"], "\t"))
    for r in rows
        m = r.method
        vs = join([string(v.name, "=", v.kind, v.kind in (:under, :trait) ? string("(", v.bound, ")") : "", ":", get(r.var_verdict, v.k, :none))
                   for v in r.vars if v.kind ∉ (:concrete, :count)], "; ")
        vf = join([string(k, ":", first(join(unique(fl), " | "), 400)) for (k, fl) in r.var_faults], " || ")
        sf = join([string(k, ":", join(unique(fl), ",")) for (k, fl) in r.var_strict], " || ")
        c = r.closed
        nref_si = c === nothing ? 0 : sum((length(v) for (k, v) in c.refusals_by if k != 0); init = 0)
        cv = cov === nothing ? "" : string(ran(m, cov, starts))
        println(io, join(Any[sigstr(m), string(basename(string(m.file)), ":", m.line), r.surface, r.declared, r.why_not, vs,
            replace(vf, "\t" => " "), replace(sf, "\t" => " "),
            c === nothing ? "" : c.closed, c === nothing ? "" : c.session, c === nothing ? "" : c.nrefusals, nref_si,
            c === nothing ? "" : length(c.nomethods), r.nomethods_walk, c === nothing ? "" : first(string(c.result), 120),
            r.result_class, r.crossing, r.tests_own, r.tests_julia, join(r.narrowed, " | "), join(r.vacuous, ","),
            join(["$k=$v" for (k, v) in r.calls], ","), cv, r.unhandled,
            c === nothing ? "" : join([string(k, ":", s) for (k, s) in c.nomethods], " | "), join(open_traits(r), ","),
            c === nothing ? "" : replace(join([string(k, ":", x) for (k, v) in c.refusals_by for x in v], " | "), "\t" => " "),
            c === nothing ? "" : c.error, realpath_or(string(m.file)), m.line], "\t"))
    end
end

pct(a, n) = n == 0 ? "-" : string(round(100a / n; digits = 1), " %")

const NUMERIC_RX = r"typeof\((\+|-|\*|/|\^|<|<=|>|>=|isless|zero|one|abs|abs2|sqrt|float|muladd|fma|min|max|isnan|isfinite|isinf|oneunit|eps|real|exp|log|inv|sign|round|floor|ceil|div|rem|mod|promote|promote_type|Base.add_sum|Base.mul_prod)\)|Type\{(Float64|Float32|Int64|Int32)\}|\b(Float64|zero|one|isless|isnan|isfinite|promote|oneunit)\(|[^A-Za-z](\+|\*|-|/|<|<=)\("

function _holder_class(h::AbstractString, rootname::String)
    (startswith(h, rootname * ".") || h == rootname) && return "the package"
    startswith(h, "Main.FTAudit.entry_") && return "the package"
    (startswith(h, "Base") || startswith(h, "Core") || startswith(h, "Compiler")) && return "Base"
    h == "?" && return "?"
    m = match(r"^([A-Za-z0-9_]+)", h)
    m === nothing && return "?"
    return isfile(joinpath(Sys.STDLIB, m.captures[1], "src", m.captures[1] * ".jl")) ? "standard libraries" : "other packages"
end

"The traits the method's check signature boxes with an open parameter (a stand-in among its parameters)."
function open_traits(r::Row)
    r.sig === nothing && return String[]
    ts = String[]
    for p in (r.sig::DataType).parameters[2:end]
        while p isa DataType && p.name in KEPT_NAMES && !isempty(p.parameters) && p.parameters[1] isa DataType &&
              p.parameters[1].name in KEPT_NAMES
            p = p.parameters[1]
        end
        if p isa DataType && p.name in KEPT_NAMES && p.parameters[1] isa Type && mentions_standin(p.parameters[1])
            X = p.parameters[1]
            t = X isa DataType && TW.istrait(X) ? string(nameof(TW.bare(X))) : string(X)
            t in ts || push!(ts, t)
        end
    end
    return ts
end

function summarize(io, label, rows::Vector{Row}, cov)
    pub = filter(r -> r.surface === :public, rows)
    forn = filter(r -> r.surface === :foreign, rows)
    surf = vcat(pub, forn)
    println(io, "== ", label)
    ndef = count(r -> r.surface === :default, rows)
    rows = filter(r -> r.surface !== :default, rows)
    println(io, "methods: ", length(rows), " (public ", length(pub), ", of other packages' functions ", length(forn),
            ", internal ", length(rows) - length(surf), "); Julia's untyped default constructors, apart: ", ndef)
    # 1. declared signatures
    nd = count(r -> r.declared === :declared, pub); ni = count(r -> r.declared === :implicit, pub)
    nc = count(r -> r.declared === :contract, pub); ns = count(r -> r.declared === :struct, pub)
    nn = count(r -> r.declared === :none, pub)
    nres = count(r -> r.declared === :none && occursin("result not written", r.why_not), pub)
    nsig = count(r -> r.declared === :none && occursin(r"arg |<:", r.why_not), pub)
    println(io, "1. public methods: ", length(pub), "; declared by @declare ", nd, ", by a trait's contract (operations) ", nc,
            ", by a struct's definition (default constructors) ", ns, ", implicitly (result written, rule 6 signature) ", ni,
            "; no declared signature ", nn, " (", pct(nn, length(pub)), "): result not written ", nres,
            ", a signature not rule 6 ", nsig, " (", pct(nsig, length(pub)), ")")
    # 2. variables
    withopen = filter(r -> any(v -> v.kind in (:open, :under), r.vars), rows)
    nvar = 0; nfault = 0; nunder = 0; nstrict = 0
    for r in rows, v in r.vars
        v.kind in (:open, :under) || continue
        v.k > 1000 && continue
        nvar += 1
        v.kind === :under && (nunder += 1)
        get(r.var_verdict, v.k, :none) === :fault && (nfault += 1)
        haskey(r.var_strict, v.k) && (nstrict += 1)
    end
    ntrait = count(r -> any(v -> v.kind === :trait, r.vars), rows)
    nopen_trait = count(r -> any(v -> v.kind in (:open, :under) && occursin(" of ", v.name), r.vars), rows)
    println(io, "2. methods with an open variable: ", length(withopen), " of ", length(rows), "; at a trait with its parameter open: ",
            nopen_trait, "; open variables ", nvar, " (bounded by an abstract type that is no trait: ", nunder,
            "): neither bounded nor parametric ", nfault, "; with a call to a fallback at the open value (the boundary's reading) ", nstrict)
    nt_own = sum(r -> r.tests_own, rows; init = 0); nt_j = sum(r -> r.tests_julia, rows; init = 0)
    println(io, "   type tests on a stand-in: in the package's code ", nt_own, " (", count(r -> r.tests_own > 0, rows), " methods), in Julia's code reached ", nt_j,
            "; branches checked again ", sum(r -> length(r.narrowed), rows; init = 0))
    bytrait = Dict{String,Int}()
    for r in rows
        for t in open_traits(r); bytrait[t] = get(bytrait, t, 0) + 1; end
    end
    println(io, "   methods at a trait with its parameter open, by trait: ", join(["$k $v" for (k, v) in sort!(collect(bytrait); by = x -> -x[2])], ", "))
    nvac = count(r -> !isempty(r.vacuous), rows)
    nvac > 0 && println(io, "   boxes with no member at the stand-in (vacuous until rule 16): ", nvac, " methods")
    # 3. results across the boundary
    ncross = count(r -> r.crossing, surf)
    println(io, "3. surface results neither concrete (rule 6) nor declared: ", ncross, " of ", length(surf), " (", pct(ncross, length(surf)), ")",
            "; only throw at the check: ", count(r -> r.result_class === :throws, surf))
    # 4. coverage
    if cov !== nothing
        starts = Dict{String,Vector{Int}}()
        for r in rows; push!(get!(Vector{Int}, starts, realpath_or(string(r.method.file))), r.method.line); end
        foreach(sort!, values(starts))
        rs = [ran(r.method, cov, starts) for r in rows]
        nno = count(x -> x === false, rs); nyes = count(x -> x === true, rs); nmiss = count(ismissing, rs)
        rss = [ran(r.method, cov, starts) for r in surf]
        println(io, "4. methods the tests never ran (no line of the method's body ran): ", nno, " of ", nno + nyes, " (", pct(nno, nno + nyes),
                "); of the surface ", count(x -> x === false, rss), " of ", count(x -> x !== missing, rss))
    else
        println(io, "4. methods the tests never ran: the line below (covapply.jl), where the package's tests ran under coverage")
    end
    # 5. verdicts
    chk = filter(r -> r.closed !== nothing && r.closed.nrefusals >= 0, surf)
    ncl = count(r -> r.closed.closed, chk); nse = count(r -> r.closed.session, chk)
    nnm = count(r -> !isempty(r.closed.nomethods), chk)
    nerr = count(r -> r.closed !== nothing && r.closed.nrefusals < 0, surf)
    nsig0 = count(r -> r.sig === nothing, surf)
    println(io, "5. surface methods checked: ", length(chk), " of ", length(surf), " (no check signature ", nsig0, ", check failed ", nerr, "); fully typed closed ",
            ncl, " (", pct(ncl, length(chk)), "), in a session ", nse, " (", pct(nse, length(chk)), "); with a \"no method\" statement ", nnm,
            "; closed and no \"no method\" ", count(r -> r.closed.closed && isempty(r.closed.nomethods), chk))
    # where the refusals are
    nb = 0; np = 0
    for r in chk
        for (k, v) in r.closed.refusals_by
            k == 0 ? (nb += length(v)) : (np += length(v))
        end
    end
    println(io, "   refusals at the surface: ", nb + np, "; at a stand-in's variable ", np, ", no variable's ", nb)
    calls = Dict{Symbol,Int}()
    for r in rows, (k, v) in r.calls; calls[k] = get(calls, k, 0) + v; end
    println(io, "   calls in the package's code that take an open value, by callee: ", join(["$k $v" for (k, v) in sort!(collect(calls); by = x -> -x[2])], ", "))
    # where the faults sit: the refusals and "no method" statements of the checks, by the module whose code holds them
    rootname = isempty(rows) ? "" : string(nameof(Base.moduleroot(rows[1].method.module)))
    where_ = Dict{String,Int}()
    for r in rows
        c = r.closed
        c === nothing && continue
        for (k, v) in c.refusals_by, x in v
            h = _holder_class(something(match(r"\[in ([^\]]+)\]$", x), (captures = ["?"],)).captures[1], rootname)
            where_[h] = get(where_, h, 0) + 1
        end
        for (k, x) in c.nomethods
            h = _holder_class(split(x, ": ")[1], rootname)
            where_[h] = get(where_, h, 0) + 1
        end
    end
    println(io, "   the faults of the checks (refusals, \"no method\"), by the code that holds them: ",
            join(["$k $v" for (k, v) in sort!(collect(where_); by = x -> -x[2])], ", "))
    # 6. the plan's §8.4: which surface methods not declared yet could be declared as they stand
    und = filter(r -> r.declared === :none && r.sig !== nothing, surf)
    asis = 0; needbound = 0; numeric = 0; sig6 = 0; viaBase = 0
    for r in und
        bad6 = !isempty(sig_rule6(r.method))
        fl = String[]
        for (k, v) in r.var_faults
            k > 1000 && continue
            append!(fl, v)
        end
        if !bad6 && isempty(fl)
            asis += 1
        else
            needbound += 1
            bad6 && (sig6 += 1)
            any(x -> occursin(NUMERIC_RX, x), fl) && (numeric += 1)
            !isempty(fl) && all(x -> occursin(r"\[in (Base|Core)\.", x) || occursin(r"^(no method|refusal)[^:]*: (Base|Core)\.", x), fl) && (viaBase += 1)
        end
    end
    println(io, "6. surface methods not declared yet: ", length(und), "; declarable as they stand (rule 6 signature, every open variable bounded or parametric) ",
            asis, " (", pct(asis, length(und)), "); needing a bound or a narrower type ", needbound, ": a signature not rule 6 ", sig6,
            ", a fault at the open variable that is numeric (+, *, <, zero, Float64, …) ", numeric, ", faults only in Base's code ", viaBase)
end

end # module
