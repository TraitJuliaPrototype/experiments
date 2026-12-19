# project: TraitWorld
# Gate (open issue 296; compiler §2.7, §3.4; the record's rule 11): every recursion cycle shares its members' faults. A
# call that one member's optimized code leaves to dispatch (`nodyncall` cleared by the optimizer's half) is each
# member's, in a plain cycle as in one with a method in fully typed mode; so a fully typed caller of another member gets
# its check, and `fully_typed` names the call as a session site. The record states the same rule: a call into a member
# of its frame's own cycle is flagged (`CRF_CYCLE`), takes no bits from code not yet finished, and has below the answer
# the cycle shares (`CallRecord.cycle`), so the record's answer agrees with the bits whatever member was finished first.
# The shapes are those of the Opus review of open issue 294's fix (p6b, p7): a plain cycle `ca` <-> `cb` whose `cb`
# keeps a covering `@noinline` call at an abstract signature (rule 4), which the session dispatches.
using TraitWorld
const CC = Base.Compiler

module Q114
const R = Ref(0)
@noinline leaf(x::Integer) = (R[] += 1; 1)
function ca(n::Int, v::Vector{Integer})
    n <= 0 && return 0
    return cb(n - 1, v) + 1
end
function cb(n::Int, v::Vector{Integer})
    leaf(v[1])
    return ca(n - 1, v)
end
end
# a cycle of two methods in fully typed mode (records in the session), the second holding the dynamic call
eval(Base.pushmeta!(:(fa(n::Int, v::Vector{Integer}) = n <= 0 ? 0 : fb(n - 1, v) + 1), :fully_typed_warn))
eval(Base.pushmeta!(:(fb(n::Int, v::Vector{Integer}) = (Q114.leaf(v[1]); fa(n - 1, v))), :fully_typed_warn))
# a fully typed caller of the plain cycle's first member
eval(Base.pushmeta!(:(ftc(n::Int, v::Vector{Integer}) = Q114.ca(n, v)), :fully_typed_warn))

module RY114
using TraitWorld
@trait_module
using ..Q114
function main(args::Vector{String})
    v = Integer[1, Int8(2)]
    return Q114.ca(length(args) + 3, v)
end
end

const TI = Tuple{Int,Vector{Integer}}
@assert precompile(ftc, (Int, Vector{Integer}))
@assert precompile(fa, (Int, Vector{Integer}))
@assert RY114.main(String[]) == 2

instance(f, T) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T.parameters...}, 1, Base.get_world_counter()))::Core.MethodMatch)
function code(f, T)
    ci = instance(f, T).cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt))
        ci = ci.next
    end
    return ci
end
nodyncall(ci) = CC.is_nodyncall(CC.decode_effects(ci.ipo_purity_bits))
val(a) = a isa GlobalRef ? getglobal(a.mod, a.name) : a isa QuoteNode ? a.value : a
function optimized(f, T, facts)
    src, _ = only(Base.code_typed_by_type(Tuple{typeof(f), T.parameters...}; optimize = true,
                                          interp = CC.NativeInterpreter(Base.get_world_counter(); facts)))
    return src
end
leaves_leaf(f, T, facts) = any(st -> Meta.isexpr(st, :call) && val(st.args[1]) === Q114.leaf, optimized(f, T, facts).code)
has_check(f, T) = any(st -> Meta.isexpr(st, :foreigncall) && st.args[1] == Expr(:tuple, QuoteNode(:jl_not_fully_typed)),
                      optimized(f, T, true).code)

# (1) the plain cycle: the member whose code holds the call, and the other member, both have the bit cleared
@assert leaves_leaf(Q114.cb, TI, false) "cb's code keeps the dynamic call of leaf"
@assert !leaves_leaf(Q114.ca, TI, false) "ca's own code holds no call of leaf"
@assert !nodyncall(code(Q114.cb, TI)) "cb: nodyncall cleared (its own code)"
@assert !nodyncall(code(Q114.ca, TI)) "ca: nodyncall cleared, the cycle shares it (open issue 296)"

# (2) a fully typed caller of ca gets its check
@assert !nodyncall(code(ftc, TI)) "ftc: nodyncall cleared through ca"
@assert has_check(ftc, TI) "ftc's code starts with fully typed mode's check"

# (3) fully_typed names the call cb's code dispatches as a session site
r = fully_typed(RY114.main, (Vector{String},))
@assert !isfullytyped(r; session = true) "RY114.main is not fully typed in a session: cb dispatches leaf"
sites = [s.call for s in r.session_sites]
@assert any(s -> occursin("leaf", s), sites) "a session site names leaf: $sites"

# (4) the record's rule 11, on the fully typed cycle (its members have records in the session)
let cia = code(fa, TI), cib = code(fb, TI)
    ra, rb = CC.call_record(cia), CC.call_record(cib)
    @assert ra !== nothing && rb !== nothing "both members of the fully typed cycle have records"
    @assert !nodyncall(cia) && !nodyncall(cib) "both members' bits cleared"
    for (r, other) in ((ra, :fb), (rb, :fa))
        @assert r.cycle & CC.CRB_DYNCALL != 0 "$(r.mi.def.name): the record keeps the answer the cycle shares"
        @assert CC.record_answer(r) & CC.CRB_DYNCALL != 0 "$(r.mi.def.name): the record's answer names a call left to dispatch"
        cyc = [x for x in r.rows if x.flags & CC.CRF_CYCLE != 0]
        @assert !isempty(cyc) "$(r.mi.def.name): its call of $other is flagged as a call into its own cycle"
        @assert all(x -> x.below & CC.CRB_DYNCALL != 0, cyc) "$(r.mi.def.name): the shared answer lies below that call"
        @assert all(x -> x.flags & (CC.CRF_INLINE | CC.CRF_BOTH) == 0, cyc) "a call into its own cycle is read at its instance"
    end
end

println("n114_cycle_shares: OK")
