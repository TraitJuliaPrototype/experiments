# Move 2's probe (E-645): a bounds check of one method as one typing pass, with three transfer functions overridden at a
# stand-in (the review of the architecture §5.3), in two forms of the stand-in:
#   :A  a concrete type (TraitWorld's `Opaque{k}`, a fresh `mutable struct <: S`, a stand-in declared under a trait);
#       the lookup is asked at a type variable under the stand-in's bound, which Julia's own `_methods_by_ftype` answers;
#   :B  a fresh trait under the bound (`@trait SB_k <: X`, `All{S, SB_k}` under an abstract type); the lookup is
#       Julia's own in the could-join mode (compiler §4.7), which keeps the methods at types that could join.
# Built only as far as the probe needs: an interpreter of the compiler's that wraps a package check's
# `NativeInterpreter` (operations, declared calls and the stop at a declaration are the compiler's, unchanged), in Julia
# code, no runtime change. No walk, no second reading, no optimizer, no verifier: the verdict is what the pass notes.
module BoundsProbe

using TraitWorld
const TW = TraitWorld
const CC = Base.Compiler
const DEBUG = get(ENV, "FTA2_DEBUG", "") == "1"
using Base.Compiler: AbstractInterpreter, NativeInterpreter, AbsIntState, InferenceState, widenconst, Const,
    MethodMatches, MethodMatchInfo, MethodMatchTarget, MethodLookupResult, FailedMethodMatch

# ---------------------------------------------------------------------------------------------------- the check's notes

struct Note
    kind::Symbol      # :nomethod, :dispatch, :builtin, :bymethods, :generated, :narrow, :result, :residual, :unhandled
    own::Bool         # in the checked module's own code (a fault) or in another owner's (listed)
    at::String
    what::String
end

mutable struct ProbeState
    form::Symbol
    root::Module
    bound::IdDict{Any,Any}           # stand-in => its bound
    notes::Vector{Note}
    memo::IdDict{Any,Any}            # a type => whether it holds a stand-in
    gmemo::IdDict{Any,Any}           # a call's type => the generalized lookup
    lookups::Int                     # calls at an open value
    generalized::Int                 # generalized lookups asked
    narrowed::Int                    # splits narrowed at the module's own function
    world::UInt
    sv::Any                          # the frame whose call is being looked up
    tsig::Float64                    # seconds in the check signatures (TraitWorld's, then Form B's traits)
    tinf::Float64                    # seconds in the typing pass
end
ProbeState(form, root) = ProbeState(form, root, IdDict{Any,Any}(), Note[], IdDict{Any,Any}(), IdDict{Any,Any}(), 0, 0, 0,
                                    Base.get_world_counter(), nothing, 0.0, 0.0)

isstandin(st::ProbeState, @nospecialize(T)) = haskey(st.bound, T)

function holds_standin(st::ProbeState, @nospecialize(T), depth::Int = 0)
    depth > 12 && return false
    T isa TypeVar && return holds_standin(st, T.ub, depth + 1)
    T isa Type || return false
    haskey(st.bound, T) && return true
    r = get(st.memo, T, nothing)
    r === nothing || return r::Bool
    r = if T isa Union
        holds_standin(st, T.a, depth + 1) || holds_standin(st, T.b, depth + 1)
    elseif T isa UnionAll
        holds_standin(st, T.var.ub, depth + 1) || holds_standin(st, T.body, depth + 1)
    elseif T isa Core.TypeofVararg
        isdefined(T, :T) && holds_standin(st, T.T, depth + 1)
    elseif T isa DataType
        any(p -> holds_standin(st, p, depth + 1), T.parameters)
    else
        false
    end
    st.memo[T] = r
    return r
end
# a lattice element: a value of a type that holds a stand-in, or a constant that is one (a stand-in's type object)
function holds_standin_lat(st::ProbeState, @nospecialize(a))
    a isa Core.TypeofVararg && return holds_standin(st, a)
    a isa Const && return (a.val isa Type && holds_standin(st, a.val)) || holds_standin(st, typeof(a.val))
    return holds_standin(st, widenconst(a))
end
# a value whose type is a stand-in itself (not a type that holds one)
standin_value(st::ProbeState, @nospecialize(a)) = a isa Core.TypeofVararg ? nothing : (t = widenconst(a); isstandin(st, t) ? t : nothing)
standin_typeobj(st::ProbeState, @nospecialize(a)) =
    a isa Const ? (a.val isa Type && holds_standin(st, a.val) ? a.val : nothing) :
    (t = widenconst(a); t isa DataType && t.name === Type.body.name && holds_standin(st, t.parameters[1]) ? t : nothing)

# The module of a frame's method; whether code is the checked module's own
function frame_module(sv)
    mi = CC.frame_instance(sv)
    def = mi.def
    return def isa Method ? def.module : def isa Module ? def : nothing
end
function within(m, root::Module)
    m isa Module || return false
    while true
        m === root && return true
        p = parentmodule(m)
        p === m && return false
        m = p
    end
end
own_frame(st::ProbeState, sv) = within(frame_module(sv), st.root)
function fn_module(@nospecialize(ft))
    ft isa DataType || return nothing
    if ft.name === Type.body.name
        X = Base.unwrap_unionall(ft.parameters[1])
        return X isa DataType ? X.name.module : nothing
    end
    return ft.name.module
end
julias(m) = m isa Module && (m === Base || m === Core || within(m, Base) || within(m, Core) ||
                             m === TW || within(m, TW) || occursin(string(Sys.STDLIB), string(something(pathof(Base.moduleroot(m)), ""))))

function note!(st::ProbeState, kind::Symbol, own::Bool, sv, what)
    at = try
        mi = CC.frame_instance(sv); string(mi.def isa Method ? mi.def.name : mi.def, " (", frame_module(sv), ")")
    catch; "?" end
    n = Note(kind, own, at, string(what))
    any(x -> x.kind === n.kind && x.own === n.own && x.at == n.at && x.what == n.what, st.notes) || push!(st.notes, n)
    return nothing
end

# ---------------------------------------------------------------------------------------------------- the interpreter

struct BoundsInterp <: AbstractInterpreter
    native::NativeInterpreter
    st::ProbeState
    mt::CC.CachedMethodTable
    owner::Any
end

CC.InferenceParams(i::BoundsInterp) = CC.InferenceParams(i.native)
CC.OptimizationParams(i::BoundsInterp) = CC.OptimizationParams(i.native)
CC.get_inference_world(i::BoundsInterp) = CC.get_inference_world(i.native)
CC.get_inference_cache(i::BoundsInterp) = CC.get_inference_cache(i.native)
CC.cache_owner(i::BoundsInterp) = i.owner
CC.method_table(i::BoundsInterp) = i.mt
CC.may_optimize(::BoundsInterp) = false          # no optimizer: the check reads the pass, not optimized code
CC.may_compress(::BoundsInterp) = false
CC.may_discard_trees(::BoundsInterp) = false
CC.code_policy(i::BoundsInterp) = CC.code_policy(i.native)
# the package check's mode, read through the wrapped interpreter (operations, declared calls, the stop at a declaration)
CC.closed_root(i::BoundsInterp) = CC.closed_root(i.native)
CC.closed_modular(i::BoundsInterp) = CC.closed_modular(i.native)
CC.reads_declarations(i::BoundsInterp, sv::AbsIntState) = CC.reads_declarations(i.native, sv)
CC.closed_package_check(i::BoundsInterp) = CC.closed_package_check(i.native)
CC.closed_build(i::BoundsInterp) = CC.closed_build(i.native)
CC.closed_process(i::BoundsInterp) = CC.closed_process(i.native)
CC.closed_package(i::BoundsInterp) = CC.closed_package(i.native)
CC.closed_program(i::BoundsInterp) = CC.closed_program(i.native)
# (the stop at a declaration notes the settled call on the check's state, read through the wrapped interpreter)
CC.closed_modular_result(i::BoundsInterp, @nospecialize(atype), @nospecialize(rt), sv::AbsIntState) =
    CC.closed_modular_result(i.native, atype, rt, sv)

# the frame whose call the lookup answers (`find_method_matches` takes none)
function CC.abstract_call_gf_by_type(interp::BoundsInterp, @nospecialize(func), arginfo::CC.ArgInfo, si::CC.StmtInfo,
                                     @nospecialize(atype), sv::AbsIntState, max_methods::Int; kws...)
    interp.st.sv = sv
    return @invoke CC.abstract_call_gf_by_type(interp::AbstractInterpreter, func, arginfo, si, atype, sv, max_methods; kws...)
end

could(f, on::Bool) = on ? (old = ccall(:jl_set_membership_could, Cint, (Cint,), 1);
                          try f() finally ccall(:jl_set_membership_could, Cint, (Cint,), old) end) : f()

# --------------------------------------------------------------------------- transfer function 1: the lookup under the bound

# Form A: each stand-in replaced by one type variable under its bound, the same variable at each of its places
function generalize(st::ProbeState, @nospecialize(T))
    vars = IdDict{Any,TypeVar}()
    body = _gen(st, T, vars, 0)
    out = body
    for (_, v) in vars
        out = UnionAll(v, out)
    end
    return out, vars
end
function _gen(st::ProbeState, @nospecialize(T), vars, depth)
    depth > 12 && return T
    if T isa Type && isstandin(st, T)
        return get!(() -> TypeVar(Symbol("_S", length(vars) + 1), st.bound[T]), vars, T)
    end
    holds_standin(st, T) || return T
    if T isa Union
        return Union{_gen(st, T.a, vars, depth + 1), _gen(st, T.b, vars, depth + 1)}
    elseif T isa Core.TypeofVararg
        return isdefined(T, :N) ? Vararg{_gen(st, T.T, vars, depth + 1), T.N} : Vararg{_gen(st, T.T, vars, depth + 1)}
    elseif T isa UnionAll
        return T   # (a stand-in under a type's own variable: left as it is)
    elseif T isa DataType
        ps = Any[_gen(st, p, vars, depth + 1) for p in T.parameters]
        return try T.name.wrapper{ps...} catch; T end
    end
    return T
end

has_open(@nospecialize(T)) = ccall(:jl_has_open_set, Cint, (Any,), T) != 0
function lookup(@nospecialize(sig), world::UInt; couldmode::Bool = false, limit::Int = 60)
    return could(couldmode) do
        Base._methods_by_ftype(sig, nothing, limit, world)
    end
end

# The narrowed signature of one arm of Form A's split: the generalized call met with the method's signature; a variable
# the method leaves alone stays its stand-in; one it narrows is the type it narrows to where that is concrete, a fresh
# stand-in under it where it is an abstract type, a fault elsewhere (a union, a tuple, a type with variables)
function narrowed_spec(st::ProbeState, @nospecialize(gen), vars, m::Method, sv)
    ti = typeintersect(gen, m.sig)
    ti === Union{} && return nothing
    back = Dict{Symbol,Any}(v.name => S for (S, v) in vars)
    subst = Pair{TypeVar,Any}[]
    while ti isa UnionAll
        v = ti.var
        S = get(back, v.name, nothing)
        val = if S !== nothing && v.ub === st.bound[S]
            S
        elseif isconcretetype(v.ub)
            v.ub
        elseif v.ub isa DataType && isabstracttype(v.ub) && !Base.has_free_typevars(v.ub) && v.ub !== Any
            st.narrowed += 1
            fresh_under!(st, v.ub)
        elseif S !== nothing && v.ub === Any
            S
        else
            note!(st, :narrow, own_frame(st, sv), sv, string("cannot narrow to ", v.ub, " (", m.name, ")"))
            return nothing
        end
        push!(subst, v => val)
        ti = ti.body
    end
    out = ti
    for (v, val) in subst
        out = try (UnionAll(v, out)){val} catch; return nothing end
    end
    return out
end
function fresh_under!(st::ProbeState, @nospecialize(S))
    T = TW.opaque_under(S, TW._fresh_number())
    T === nothing && return S
    st.bound[T] = S
    return T
end

function mkmatch(@nospecialize(spec), m::Method, covers::Bool)
    env = ccall(:jl_type_intersection_with_env, Any, (Any, Any), spec, m.sig)::Core.SimpleVector
    return Core.MethodMatch(spec, env[2]::Core.SimpleVector, m, covers)
end
function matches_of(ms::Vector{Any}, @nospecialize(atype), res)
    lr = MethodLookupResult(ms, res isa MethodMatches ? res.info.results.valid_worlds : CC.WorldRange(), false, nothing)
    full = any(x -> (x::Core.MethodMatch).fully_covers, ms)
    info = MethodMatchInfo(lr, Core.methodtable, atype, full)
    return MethodMatches(MethodMatchTarget[MethodMatchTarget(ms[k], info.edges, k) for k in 1:length(ms)], info,
                         lr.valid_worlds)
end
matches_list(res) = res isa MethodMatches ? Any[t.match for t in res.applicable] :
                    res isa CC.UnionSplitMethodMatches ? Any[t.match for t in res.applicable] : Any[]
covers(res) = res isa MethodMatches ? res.info.fullmatch :
              res isa CC.UnionSplitMethodMatches ? all(i -> i.fullmatch, res.info.split) : false

function CC.find_method_matches(interp::BoundsInterp, argtypes::Vector{Any}, @nospecialize(atype);
                                max_union_splitting::Int = CC.InferenceParams(interp).max_union_splitting,
                                max_methods::Int = CC.InferenceParams(interp).max_methods)
    st = interp.st
    sv = st.sv
    open = holds_standin(st, atype)
    if !open
        res = @invoke CC.find_method_matches(interp::AbstractInterpreter, argtypes, atype; max_union_splitting, max_methods)
        # the module's own code at no open value: a call left to dispatch (the build's verifier's fault, read here from
        # the lookup: more than one match, or one that does not cover)
        if sv !== nothing && own_frame(st, sv)
            settled = res isa FailedMethodMatch ? false :
                      res isa CC.UnionSplitMethodMatches ? covers(res) : (covers(res) && length(matches_list(res)) <= 1)
            settled || note!(st, isempty(matches_list(res)) && !(res isa FailedMethodMatch) ? :nomethod : :dispatch, true, sv,
                             string(isempty(matches_list(res)) ? "no method: " : "left to dispatch: ", atype))
        end
        return res
    end
    st.lookups += 1
    ft = (atype isa DataType && !isempty(atype.parameters)) ? atype.parameters[1] : Any
    fm = fn_module(ft)
    ownfn = within(fm, st.root)
    ownsv = sv !== nothing && own_frame(st, sv)
    # Julia's own lookup at the stand-in (Form B: a fresh trait, asked as Julia asks any abstract type)
    res = @invoke CC.find_method_matches(interp::AbstractInterpreter, argtypes, atype; max_union_splitting, max_methods)
    # the lookup under the bound
    if st.form === :A
        gen, vars = generalize(st, atype)
        G = get!(st.gmemo, atype) do
            st.generalized += 1
            lookup(gen, st.world; couldmode = any(v -> has_open(v.ub), values(vars)))
        end
    else
        vars = nothing; gen = atype
        G = get!(st.gmemo, atype) do
            st.generalized += 1
            lookup(atype, st.world; couldmode = true)
        end
    end
    # a generated function at an open value: nothing is evaluated at a stand-in
    if G isa Vector
        for mm in G
            m = (mm::Core.MethodMatch).method
            isdefined(m, :generator) && note!(st, :generated, ownsv, sv, string("generated ", m.name, " at ", atype))
        end
    end
    L = matches_list(res)
    uniform = G isa Vector && length(G) == 1 && (G[1]::Core.MethodMatch).fully_covers &&
              length(L) == 1 && (L[1]::Core.MethodMatch).method === (G[1]::Core.MethodMatch).method
    DEBUG && println("    lookup ", st.form, " ", atype, ": G ", G isa Vector ? [string(x.method.sig, x.fully_covers ? " covers" : "") for x in G] : G,
                     "; L ", [string(x.method.sig) for x in L], ownfn ? " (own)" : "", ownsv ? " [own code]" : "")
    uniform && return res
    Gfull = G isa Vector && any(mm -> (mm::Core.MethodMatch).fully_covers, G)
    if ownfn && G isa Vector && !isempty(G) && res isa MethodMatches
        # the module's own function: every method that may take the call for some type under the bound, each at the
        # stand-in narrowed to what its signature asks; their results joined (lemma H as the rule of the lookup)
        Gfull || note!(st, :nomethod, ownsv, sv, string("no method for some type under the bound: ", atype))
        ms = Any[]
        for mm in G
            mm = mm::Core.MethodMatch
            m = mm.method
            spec = if st.form === :A
                atype <: m.sig ? atype : narrowed_spec(st, gen, vars, m, sv)
            else
                atype <: m.sig ? atype : (st.narrowed += 1; mm.spec_types)
            end
            spec === nothing && continue
            Base.has_free_typevars(spec) && (note!(st, :narrow, ownsv, sv, string("cannot narrow: ", spec)); continue)
            push!(ms, mkmatch(spec, m, mm.fully_covers))
        end
        isempty(ms) && return res
        return matches_of(ms, atype, res)
    end
    # another owner's function (Julia's, the library's, another package's)
    Lfull = covers(res) && !isempty(L)
    # (a lookup with too many methods under the bound has some)
    if !Lfull && (!(G isa Vector) || !isempty(G))
        note!(st, :nomethod, ownsv, sv, string("raises at the stand-in, may return under the bound: ", atype))
    elseif !Gfull && G isa Vector && !isempty(G)
        note!(st, :nomethod, ownsv, sv, string("no method for some type under the bound: ", atype))
    elseif !(G isa Vector)
        jl = julias(fm)
        note!(st, jl ? :residual : :dispatch, ownsv && !jl, sv, string("too many methods under the bound: ", atype))
    else
        # a type test by dispatch in another owner's function: rule 14's residual where it is Julia's, a fault where it
        # is another package's and the call is the module's own (default deny)
        jl = julias(fm)
        note!(st, jl ? :residual : :dispatch, ownsv && !jl, sv,
              string(jl ? "rests on " : "another package's ", ft, " at ", atype, " (", length(G), " methods under the bound)"))
    end
    return res
end

# --------------------------------------------------------------------------- transfer function 2: the table of builtins

const FIELD_BUILTINS = Any[getfield, setfield!, isdefined, nfields, Core.sizeof, swapfield!, modifyfield!, replacefield!,
                           Core.setfieldonce!, Core.fieldtype, Core.get_binding_type]
const TESTS = Any[isa, (<:), (===), Core.ifelse, typeassert]
const BY_METHODS = Any[Core._hasmethod, applicable]

function CC.builtin_tfunction(interp::BoundsInterp, @nospecialize(f), argtypes::Vector{Any}, sv::Union{AbsIntState,Nothing})
    st = interp.st
    if sv !== nothing && any(a -> holds_standin_lat(st, a), argtypes)
        r = builtin_table(interp, st, f, argtypes, sv)
        r === nothing || return r
    end
    return @invoke CC.builtin_tfunction(interp::AbstractInterpreter, f, argtypes, sv)
end

function builtin_table(interp, st::ProbeState, @nospecialize(f), argtypes::Vector{Any}, sv)
    own = own_frame(st, sv)
    if any(x -> x === f, FIELD_BUILTINS) && !isempty(argtypes)
        obj = argtypes[1]
        if standin_value(st, obj) !== nothing
            # a field, the layout or the size of the stand-in itself: refused
            note!(st, :builtin, own, sv, string(f, " at the stand-in ", widenconst(obj)))
            return Any
        elseif standin_typeobj(st, obj) !== nothing
            # the stand-in's type object read (its flags, layout, fields): not folded, its declared type
            wide = Any[widenconst(a) for a in argtypes]
            return @invoke CC.builtin_tfunction(interp::AbstractInterpreter, f, wide, sv)
        end
        return nothing
    elseif any(x -> x === f, BY_METHODS)
        note!(st, :bymethods, own, sv, string(f, " at ", join(map(a -> string(widenconst(a)), argtypes), ", ")))
        return Bool
    elseif f === isa && length(argtypes) == 2
        return test_answer(st, argtypes[1], argtypes[2])
    elseif f === (===) && length(argtypes) == 2
        a, b = argtypes
        a isa Const && b isa Const && return nothing
        ga = gen_of(st, a); gb = gen_of(st, b)
        (ga !== nothing && gb !== nothing && typeintersect(ga, gb) === Union{}) && return Const(false)
        return Bool
    elseif f === (<:) && length(argtypes) == 2
        return Bool
    elseif f isa Core.IntrinsicFunction
        any(a -> standin_value(st, a) !== nothing, argtypes) &&
            note!(st, :builtin, own, sv, string(f, " at the stand-in"))
        return nothing
    end
    return nothing
end
# the type of a value under the bound (Form A: generalized; Form B: the trait itself)
function gen_of(st::ProbeState, @nospecialize(a))
    a isa Const && return Core.Typeof(a.val)
    t = widenconst(a)
    holds_standin(st, t) || return t
    st.form === :A ? first(generalize(st, t)) : t
end
# `isa` at a stand-in: decided only where it holds, or fails, at every type under the bound
function test_answer(st::ProbeState, @nospecialize(x), @nospecialize(T))
    T isa Const || return Bool
    T = T.val
    T isa Type || return Bool
    holds_standin(st, T) && return Bool
    g = gen_of(st, x)
    g <: T && return Const(true)
    could(st.form === :B) do
        typeintersect(g, T)
    end === Union{} && return Const(false)
    return Bool
end

# ------------------------------------------------------------------------------------ narrowing by a test, in the pass

function CC.abstract_call_builtin(interp::BoundsInterp, f::Core.Builtin, arginfo::CC.ArgInfo, sv::AbsIntState)
    st = interp.st
    (; fargs, argtypes) = arginfo
    if (f === isa || f === (===)) && length(argtypes) == 3 && fargs isa Vector{Any}
        S = standin_value(st, argtypes[2])
        if S !== nothing
            slot = CC.ssa_def_slot(fargs[2], sv)
            if slot isa Core.SlotNumber
                T = f === isa ? (argtypes[3] isa Const ? argtypes[3].val : nothing) :
                    (argtypes[3] isa Const && Base.issingletontype(typeof(argtypes[3].val)) ? typeof(argtypes[3].val) : nothing)
                if T isa Type && !holds_standin(st, T)
                    rt = f === isa ? test_answer(st, argtypes[2], argtypes[3]) : Bool
                    rt isa Const && return rt
                    then = narrow_to(st, S, T, sv)
                    then === nothing && return Bool
                    return CC.Conditional(slot, then, S)
                end
            end
        end
    end
    return @invoke CC.abstract_call_builtin(interp::AbstractInterpreter, f, arginfo, sv)
end
# the stand-in in the branch where `x isa T` holds: the type itself where the bound meets it at a concrete type; a fresh
# stand-in under the meeting where it is an abstract type (Form B: the meeting in the could-join mode)
function narrow_to(st::ProbeState, @nospecialize(S), @nospecialize(T), sv)
    b = st.form === :A ? st.bound[S] : S
    I = could(() -> typeintersect(b, T), st.form === :B)
    I === Union{} && return nothing
    st.narrowed += 1
    isconcretetype(I) && return I
    if I isa DataType && isabstracttype(I) && !Base.has_free_typevars(I)
        return st.form === :A ? fresh_under!(st, I) : I
    end
    note!(st, :narrow, own_frame(st, sv), sv, string("cannot narrow to ", I))
    return T isa Type && !Base.has_free_typevars(T) ? T : nothing
end

# The fourth change (opt-in, FTA2_NARROW=1): Julia keeps a branch's refinement only where the tested type is below the
# slot's type (`conditional_change`); a concrete stand-in has nothing below it, a fresh trait only its members. The
# change: at a stand-in of the check in progress, a refinement to a type under its bound is kept.
const ACTIVE = Ref{Any}(nothing)
function narrow_ok(@nospecialize(oldtyp), @nospecialize(newtyp))
    st = ACTIVE[]
    st isa ProbeState || return false
    (oldtyp isa Type && newtyp isa Type && isstandin(st, oldtyp)) || return false
    b = st.bound[oldtyp]
    return could(() -> newtyp <: (st.form === :A ? b : Core.All{Tuple{oldtyp, b}}) || newtyp <: b, st.form === :B)
end
function install_narrowing!()
    Core.eval(CC, quote
        function conditional_change(𝕃ᵢ::AbstractLattice, currstate::VarTable, condt::Conditional, then_or_else::Bool)
            vtype = currstate[condt.slot]
            oldtyp = vtype.typ
            newtyp = then_or_else ? condt.thentype : condt.elsetype
            if iskindtype(newtyp)
            elseif ⊑(𝕃ᵢ, ignorelimited(newtyp), ignorelimited(oldtyp))
            elseif newtyp isa Type && set_type_place(newtyp)
            elseif $(narrow_ok)(ignorelimited(oldtyp), ignorelimited(newtyp))
            elseif condt.isdefined && then_or_else === :then && vtype.undef
                return StateRefinement(condt.slot, oldtyp, false)
            else
                return nothing
            end
            if oldtyp isa LimitedAccuracy
                newtyp = tmerge(𝕃ᵢ, newtyp, LimitedAccuracy(Bottom, oldtyp.causes))
            end
            newundef = condt.isdefined ? !then_or_else : vtype.undef
            return StateUpdate(SlotNumber(condt.slot), VarState(newtyp, newundef), true)
        end
    end)
    return nothing
end

# --------------------------------------------------------------------------- transfer function 3: no evaluation at a stand-in

function CC.concrete_eval_eligible(interp::BoundsInterp, @nospecialize(f), result::CC.MethodCallResult,
                                   arginfo::CC.ArgInfo, sv::AbsIntState)
    any(a -> holds_standin_lat(interp.st, a), arginfo.argtypes) && return :none
    return @invoke CC.concrete_eval_eligible(interp::AbstractInterpreter, f, result, arginfo, sv)
end

# ---------------------------------------------------------------------------------------------------- the driver

# the stand-ins of a check signature, with their bounds (TraitWorld's: `Opaque{k}` under `Any`, a stand-in under an
# abstract type or declared under a trait)
function register!(st::ProbeState, vars)
    for v in vars
        S = v.standin
        S isa DataType || continue
        TW.is_standin(S) || continue
        st.bound[S] = v.kind === :open ? Any : v.bound isa Type ? v.bound : Any
    end
end
function register_all!(st::ProbeState, @nospecialize(sig))
    # stand-ins TraitWorld made inside a box's parameters (a trait's parameter left open)
    walk(T, d) = d > 10 ? nothing : T isa DataType ? (TW.is_standin(T) && !haskey(st.bound, T) &&
                     (st.bound[T] = (u = get(TW._UNDER_OF, T, nothing); u === nothing ? Any : u[1]));
                     foreach(p -> walk(p, d + 1), T.parameters)) :
                 T isa Union ? (walk(T.a, d + 1); walk(T.b, d + 1)) : nothing
    walk(sig, 0)
end

# Form B's stand-ins: a fresh trait per stand-in of Form A's signature, under its bound
module BStand
using TraitWorld
@trait_module
end
const _BN = Ref(0)
function btrait(@nospecialize(bound))
    _BN[] += 1
    name = Symbol("SB_", _BN[])
    if bound !== Any && TW._istrait_type(bound)
        Core.eval(BStand, :(@trait $name <: $bound))
        return Base.invokelatest(getglobal, BStand, name)
    end
    Core.eval(BStand, :(@trait $name))
    X = Base.invokelatest(getglobal, BStand, name)
    return bound === Any ? X : Core.All{Tuple{bound, X}}
end
function to_formB(stA::ProbeState, @nospecialize(sig), stB::ProbeState, cache::IdDict{Any,Any})
    subst(T, d) = d > 12 ? T :
        T isa Type && haskey(stA.bound, T) ? get!(() -> (X = btrait(stA.bound[T]); stB.bound[X] = stA.bound[T]; X), cache, T) :
        T isa Union ? Union{subst(T.a, d + 1), subst(T.b, d + 1)} :
        T isa DataType && !isempty(T.parameters) && holds_standin(stA, T) ?
            (try T.name.wrapper{Any[subst(p, d + 1) for p in T.parameters]...} catch; T end) : T
    return subst(sig, 0)
end

"""
    check_entries(ms, form; root) -> (verdicts, state)

Each method of `ms` checked at its check signature (TraitWorld's, Form B with its stand-ins replaced by fresh traits)
in one pass of the compiler's inference with the bounds check's transfer functions. A verdict: the faults the pass
noted in the module's own code, and the entry's result against its declared result (rule 10).
"""
function check_entries(ms::Vector{Method}, form::Symbol; root::Module, owner = nothing, assumed_from_places::Bool = true)
    st = ProbeState(form, root)
    stA = form === :A ? st : ProbeState(:A, root)
    sigs = Any[]; assumed = Any[]
    bcache = IdDict{Any,Any}()
    t0 = time()
    for m in ms
        cs = TW._served_check_signature(m, TW.check_signature(m))
        if cs.sig === nothing
            push!(sigs, nothing); continue
        end
        seeds, pvars = TW._place_seeds(cs.sig, 2)
        register!(stA, cs.vars); register!(stA, pvars); register_all!(stA, cs.sig)
        for (X, M) in seeds; push!(assumed, M => X); end
        push!(sigs, form === :A ? cs.sig : to_formB(stA, cs.sig, st, bcache))
    end
    st.tsig = time() - t0
    base = TW._build_base()
    # (the world after Form B's traits are declared)
    world = Base.get_world_counter()
    st.world = world
    cc = CC.ClosedCheck(base; package = true, hook = nothing, assumed, unopt = false, modular = true, root)
    native = NativeInterpreter(world; inf_params = CC.InferenceParams(; force_enable_inference = true), closed = cc)
    interp = BoundsInterp(native, st, CC.CachedMethodTable(CC.OverlayMethodTable(world, base)),
                          owner === nothing ? st : owner)
    verdicts = Vector{Any}(undef, length(ms))
    mq = ccall(:jl_set_membership_query_world, UInt, (UInt,), world)
    active = CC.CLOSED_ACTIVE[]
    lastst = ACTIVE[]
    try
        ACTIVE[] = st
        CC.CLOSED_ACTIVE[] = cc
        for a in assumed
            CC.note_used_type!(a.first, a.second)
        end
        for (i, m) in enumerate(ms)
            sig = sigs[i]
            if sig === nothing
                verdicts[i] = (method = m, sig = nothing, notes = Note[Note(:unhandled, true, string(m.name), "no check signature")], rt = nothing)
                continue
            end
            n0 = length(st.notes)
            # (the entry's own method at its check signature)
            env = ccall(:jl_type_intersection_with_env, Any, (Any, Any), sig, m.sig)::Core.SimpleVector
            if env[1] === Union{}
                verdicts[i] = (method = m, sig, notes = Note[Note(:unhandled, true, string(m.name), "the signature meets no method")], rt = nothing)
                continue
            end
            mi = CC.specialize_method(m, sig, env[2]::Core.SimpleVector)
            t1 = time()
            rt = try
                fr = CC.typeinf_frame(interp, mi, false)
                fr === nothing ? Any : widenconst(fr.result.result)
            catch e
                bt = sprint(Base.show_backtrace, catch_backtrace())
                push!(st.notes, Note(:unhandled, true, string(m.name), string("the pass raised: ", sprint(showerror, e))[1:min(end, 300)]))
                DEBUG && println("    backtrace: ", first(replace(bt, r"\s+" => " "), 1500))
                Any
            end
            st.tinf += time() - t1
            # rule 10: the result within the declaration (a method of a declared function)
            drt = try CC.declared_function_result(sig.parameters[1], sig) catch; nothing end
            if drt !== nothing && rt !== Union{} && !(rt <: drt)
                push!(st.notes, Note(:result, true, string(m.name), string("returns ", rt, ", outside the declared ", drt)))
            end
            verdicts[i] = (method = m, sig, notes = st.notes[n0+1:end], rt)
        end
    finally
        ACTIVE[] = lastst
        CC.CLOSED_ACTIVE[] = active
        ccall(:jl_set_membership_query_world, UInt, (UInt,), mq)
    end
    return verdicts, st
end

faults(v) = filter(n -> n.own && n.kind !== :residual, v.notes)
passes(v) = v.sig !== nothing && isempty(faults(v))

end # module
