# Gate (open issue 294's rule at a covering lookup; compiler §2.7, §3.4; the record's rule 4): a lookup that covers its
# call is settled where its match is a case the session's inliner makes: code it can run without dispatch, an instance
# at a compileable signature or the callee's constant in the call's place. A covering match at an abstract signature,
# not `@nospecialize` and not inlined, has no instance to invoke (`compileable_specialization`), so the session's code
# keeps the dynamic call and the record leaves the call to dispatch; a closed build invokes the instance at the call's
# types and settles it. A covering match at a concrete signature, at a `@nospecialize` argument, or with a constant
# result is settled. In each case the record, the bits and the optimized code agree.
const CC = Base.Compiler

# (owner-only functions of a module that declares facts: a call at an abstract type is a fact, compiler §1.3, facts §3)
module G112
Base.Experimental.@compiler_options facts=true owner_only=true
const R = Ref(0)
@noinline c(x::Integer) = (R[] += 1; 1)                     # abstract, not inlined: no instance to invoke
@noinline ck(x::Int) = (R[] += 1; 1)                        # concrete
@noinline cn(@nospecialize(x::Integer)) = (R[] += 1; 1)     # abstract at a `@nospecialize` argument: compileable
@noinline cc(x::Integer) = 1                                # a constant result, put in the call's place
end

eval(Base.pushmeta!(:(abstr(v::Vector{Integer}) = G112.c(v[1])), :fully_typed_warn))
eval(Base.pushmeta!(:(concr(v::Vector{Int}) = G112.ck(v[1])), :fully_typed_warn))
eval(Base.pushmeta!(:(nospec(v::Vector{Integer}) = G112.cn(v[1])), :fully_typed_warn))
eval(Base.pushmeta!(:(consta(v::Vector{Integer}) = G112.cc(v[1])), :fully_typed_warn))
for (f, T) in ((abstr, (Vector{Integer},)), (concr, (Vector{Int},)), (nospec, (Vector{Integer},)), (consta, (Vector{Integer},)))
    @assert precompile(f, T)
end

instance(f, T) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
function code(f, T)
    ci = instance(f, T).cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt))
        ci = ci.next
    end
    return ci
end
bits(ci) = (e = CC.decode_effects(ci.ipo_purity_bits); (CC.is_nortsite(e), CC.is_nodyncall(e)))
function row(ci, callee)
    r = CC.call_record(ci)
    r === nothing && return nothing
    for x in r.rows
        x.flags & CC.CRF_NESTED == 0 || continue
        x.callee === getglobal(G112, callee) && return x
        any(t -> (mi = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t; mi isa Core.MethodInstance && mi.def.name === callee),
            x.targets) && return x
    end
    return nothing
end
val(a) = a isa GlobalRef ? getglobal(a.mod, a.name) : a isa QuoteNode ? a.value : a
# the optimized code at the code's policy: whether a call of `callee` is left in it (a dynamic call)
function leaves_call(f, T, callee::Symbol)
    src, _ = only(Base.code_typed_by_type(Tuple{typeof(f), T...}; optimize = true,
                                          interp = CC.NativeInterpreter(Base.get_world_counter(); facts = true)))
    fn = getglobal(G112, callee)
    return any(st -> Meta.isexpr(st, :call) && val(st.args[1]) === fn, src.code)
end

# (1) a covering match at an abstract signature, not inlined: the session dispatches it, the record says so
let T = (Vector{Integer},), ci = code(abstr, T), r = row(ci, :c)
    @assert r !== nothing && r.flags & CC.CRF_COVERING != 0 "the lookup covers the call"
    @assert r.kind === CC.CR_DYNAMIC "the session's record leaves the call to dispatch: kind $(r.kind)"
    @assert !bits(ci)[2] "nodyncall cleared ($(bits(ci)))"
    @assert leaves_call(abstr, T, :c) "the session's code leaves a call of c"
    keep = CC.ClosedCheck(nothing)
    w = Base.get_world_counter()
    CC.closed_check(Any[instance(abstr, T)], w, nothing; keep)
    rc = nothing
    for x in keep.codes
        CC.get_ci_mi(x).def.name === :abstr && (rc = row(x, :c))
    end
    CC.closed_drop!(keep, w)
    @assert rc !== nothing && CC.cr_settled(rc.kind) "a closed build's record settles it: kind $(rc === nothing ? nothing : rc.kind)"
end

# (2) to (4) a covering match the session's code runs without dispatch: settled, nothing left to dispatch
for (f, T, callee, what) in ((concr, (Vector{Int},), :ck, "a concrete signature"),
                             (nospec, (Vector{Integer},), :cn, "a @nospecialize argument"),
                             (consta, (Vector{Integer},), :cc, "a constant result"))
    ci = code(f, T)
    r = row(ci, callee)
    @assert r === nothing || CC.cr_settled(r.kind) "$what: the record settles the call: kind $(r.kind)"
    @assert bits(ci)[2] "$what: nodyncall set ($(bits(ci)))"
    @assert !leaves_call(f, T, callee) "$what: no call of $callee left"
end

println("n112_covering_lookup: OK")
