# project: TraitWorld
# Gate (the review of FT-A3's design, B5; open issue 282; compiler §2.7, §3.4; the record's rule 6): a lookup flagged
# ambiguous at a value known by a set is left to dispatch, not "no method": Julia's inliner makes no case of it, the
# session's code keeps the dynamic call, and when it runs, the member's own method may take it (the ambiguity is at one
# member, not at every one). The record's row is kind "left to dispatch" with `CRF_AMBIGUOUS`, the code's `nodyncall`
# is cleared, and the call returns at a member the ambiguity does not meet. At concrete types the lookup lists no method
# for an ambiguous call: "no method", in the record as in Julia.
using TraitWorld
const CC = Base.Compiler

module G115
using TraitWorld
@trait_module
export Sh115, A115, B115
@trait Sh115 begin
    ar115(s::Sh115)::Float64
end
struct A115; a::Float64; end
struct B115; b::Float64; end
@implement Sh115 A115 begin
    ar115(s) = s.a
end
@implement Sh115 B115 begin
    ar115(s) = s.b
end
end
# (owner-only functions of a module that declares facts: the call at the set is a lookup by facts, compiler §1.3)
module F115
Base.Experimental.@compiler_options facts=true owner_only=true
using ..G115
g115(x::G115.Sh115, y::Int) = 1          # at the set
g115(x::G115.A115, y) = 2                # at one member: ambiguous with the first at (A115, Int) only
end
using .G115
eval(Base.pushmeta!(:(fsh(v::Vector{G115.Sh115}) = F115.g115(v[1], 1)), :fully_typed_warn))
eval(Base.pushmeta!(:(fconc(v::Vector{G115.A115}) = F115.g115(v[1], 1)), :fully_typed_warn))
const VB = G115.Sh115[G115.B115(1.0)]
@assert fsh(VB) == 1 "at a member the ambiguity does not meet, the member's own method takes the call"
@assert precompile(fconc, (Vector{G115.A115},))

instance(f, T) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
function code(f, T)
    ci = instance(f, T).cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt) && CC.ci_policy_facts(ci))
        ci = ci.next
    end
    return ci
end
nodyncall(ci) = CC.is_nodyncall(CC.decode_effects(ci.ipo_purity_bits))
val(a) = a isa GlobalRef ? getglobal(a.mod, a.name) : a isa QuoteNode ? a.value : a
leaves_call(f, T) = (src = only(Base.code_typed_by_type(Tuple{typeof(f), T...}; optimize = true,
                                interp = CC.NativeInterpreter(Base.get_world_counter(); facts = true)))[1];
                     any(st -> Meta.isexpr(st, :call) && val(st.args[1]) === F115.g115, src.code))
function grow(ci)
    r = CC.call_record(ci)
    @assert r !== nothing "a method in fully typed mode has a record in the session"
    for x in r.rows
        x.flags & CC.CRF_NESTED == 0 || continue
        x.callee === F115.g115 && return x
    end
    return nothing
end

# (1) at a value known by the set: the lookup is flagged ambiguous; the record leaves the call to dispatch, the bit is
# cleared, the code keeps the call
let T = (Vector{G115.Sh115},), ci = code(fsh, T), r = grow(ci)
    ms = Base._methods_by_ftype(Tuple{typeof(F115.g115), G115.Sh115, Int}, -1, Base.get_world_counter())
    @assert r !== nothing "the call's row keeps its callee (a call not settled)"
    @assert r.flags & CC.CRF_AMBIGUOUS != 0 "the lookup is flagged ambiguous: flags $(string(r.flags; base = 16))"
    @assert r.kind === CC.CR_DYNAMIC "left to dispatch, not no method: kind $(r.kind)"
    @assert !nodyncall(ci) "nodyncall cleared"
    @assert leaves_call(fsh, T) "the session's code keeps the dynamic call of g115"
    @assert CC.record_answer(CC.call_record(ci)) & CC.CRB_DYNCALL != 0 "the record's answer and the bit agree"
end

# (2) at the member the ambiguity meets (concrete types): no method applies, "no method", in the record and in Julia
let T = (Vector{G115.A115},), ci = code(fconc, T), r = grow(ci)
    @assert r !== nothing && r.kind === CC.CR_NOMETHOD "at concrete types an ambiguous call is no method: kind $(r === nothing ? nothing : r.kind)"
    @assert try fconc([G115.A115(1.0)]); false catch e; e isa MethodError end "Julia raises the ambiguity's MethodError"
end

# (3) C-189, an expected failure: an operation's call on a value known by its trait is no fault of the modes (compiler
# §2.7), and the record reads it settled; the bit counts the dynamic call the split leaves past its cases, so the code
# starts with the check (which asks the build's check). Retiring C-189 flips this case.
eval(Base.pushmeta!(:(fop(v::Vector{G115.Sh115}) = G115.ar115(v[1])), :fully_typed_warn))
@assert precompile(fop, (Vector{G115.Sh115},))
let ci = code(fop, (Vector{G115.Sh115},)), r = CC.call_record(ci)
    rows = [x for x in r.rows if x.flags & CC.CRF_NESTED == 0 && x.kind === CC.CR_OPERATION]
    @assert !isempty(rows) "the record reads the call as an operation's (settled)"
    @assert CC.record_answer(r) & CC.CRB_DYNCALL == 0 "the record names no call left to dispatch"
    @assert !nodyncall(ci) "C-189: the bit counts the operation's dynamic call past its cases (an expected failure)"
end

println("n115_ambiguous_lookup: OK")
