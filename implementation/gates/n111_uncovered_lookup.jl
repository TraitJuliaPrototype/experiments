# project: TraitWorld
# Gate (open issue 294's rule; compiler §2.7, §3.4; the record's rules 4, 5 and 7): a lookup that does not cover its
# call. Where every match is a case Julia's inliner makes (static parameters known, a signature within its method's that a
# split tests, and code the session can run without dispatch: an instance at a compileable signature, or the callee's
# constant), the code is the cases and Julia's `MethodError` in the rest (`Core.throw_methoderror`): nothing is left to
# dispatch, so the code's `nodyncall` stays set and the record reads the call settled. That holds where a split of a union
# has no method (Base's `memoryref` at a union of a `MemoryRef` and a `Vector`), and at both policies. Where a match is no
# case the code leaves the call to dispatch: `nodyncall` cleared, the record's row not settled. That is so for a match
# with unknown static parameters, for more methods than inference splits, and, in a session, for a match at a signature
# that is not compileable (an abstract type, a set) whose callee the session does not inline: Julia's
# `compileable_specialization` has no instance to invoke there. A closed build invokes the instance at the call's own
# types, so its record settles that call. In each case the record, the bits and the optimized code agree. A method
# defined later that meets the signature the lookup does not cover ends the code (its edge).
using TraitWorld
const CC = Base.Compiler

# (owner-only functions of a module that declares facts: a call at `Any` is a fact, compiler §1.3, facts §3)
module G111
Base.Experimental.@compiler_options facts=true owner_only=true
g(x::Int) = x + 1
g(x::Float64) = x + 2.0
m(x::Int) = x + 1
h(x::Int) = x + 1
h(x::Vector{T}) where {T} = length(x)
k(x::Int) = 1
k(x::Float64) = 2
k(x::String) = 3
k(x::Symbol) = 4
k(x::Char) = 5
# (a side effect on a typed global: a body with no call left to dispatch that inference does not fold to a constant)
const R = Ref(0)
@noinline a(x::Integer) = (R[] += 1; 1)           # matches at abstract signatures, not inlined
@noinline a(x::AbstractFloat) = (R[] += 2; 2)
end
# a method at a set, not inlined (TraitCSV's `fillcolumn(c::CSVColumn, …)`), in a trait module
module G111S
using TraitWorld
@trait_module
@trait Shp111 begin
    area111(x::Shp111)::Float64
end
struct Sq111
    s::Float64
end
area111(q::Sq111) = q.s * q.s
@implement Shp111 Sq111
const R = Ref(0)
@noinline fill111(c::Shp111, k::Int) = (R[] += k; true)
end

# in a fully typed mode, so that the session writes their records (compiler §3.4); compiled by facts (§2.7). Each takes a
# container, so that its call is at the element's type and the code is compiled at a dispatch tuple
eval(Base.pushmeta!(:(uncov(v::Vector{Any}) = G111.g(v[1])), :fully_typed_warn))             # two cases, the rest raises
eval(Base.pushmeta!(:(unionpart(v::Vector{Union{Int,String}}) = G111.m(v[1])), :fully_typed_warn))  # a split no method takes
eval(Base.pushmeta!(:(sparams(v::Vector{Any}) = G111.h(v[1])), :fully_typed_warn))           # a match with unknown static parameters
eval(Base.pushmeta!(:(many(v::Vector{Any}) = G111.k(v[1])), :fully_typed_warn))              # more methods than inference splits
plainuncov(v::Vector{Any}) = G111.g(v[1])                                                    # plain code: the same rule
eval(Base.pushmeta!(:(abstr(v::Vector{Any}) = G111.a(v[1])), :fully_typed_warn))              # matches at abstract signatures
eval(Base.pushmeta!(:(atset(v::Vector{Any}) = G111S.fill111(v[1], 1)), :fully_typed_warn))   # a method at a set
const VA = (Vector{Any},)
const VU = (Vector{Union{Int,String}},)
for (f, T) in ((uncov, VA), (unionpart, VU), (sparams, VA), (many, VA), (plainuncov, VA), (abstr, VA), (atset, VA))
    @assert precompile(f, T)
end

instance(f, T) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
# the session's code of the instance (Julia's owner), valid now
function code(f, T)
    ci = instance(f, T).cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt))
        ci = ci.next
    end
    return ci
end
bits(ci) = (e = CC.decode_effects(ci.ipo_purity_bits); (CC.is_nortsite(e), CC.is_nodyncall(e)))
# the code's row of the call of `callee`
function row(ci, callee)
    r = CC.call_record(ci)
    r === nothing && return nothing
    for x in r.rows
        x.flags & CC.CRF_NESTED == 0 || continue
        any(t -> (mi = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t; mi isa Core.MethodInstance && mi.def.name === callee),
            x.targets) && return x
        x.callee === (isdefined(G111, callee) ? getglobal(G111, callee) : getglobal(G111S, callee)) && return x
    end
    return nothing
end
# the optimized code at the code's policy, as inference and the optimizer make it again (the session keeps no tree):
# whether a call of `callee` is left in it (a dynamic call), and whether it raises `MethodError` in a rest
function optimized(f, T, facts::Bool, callee::Symbol)
    interp = CC.NativeInterpreter(Base.get_world_counter(); facts)
    src, _ = only(Base.code_typed_by_type(Tuple{typeof(f), T...}; optimize = true, interp))
    fn = isdefined(G111, callee) ? getglobal(G111, callee) : getglobal(G111S, callee)
    val(a) = a isa GlobalRef ? getglobal(a.mod, a.name) : a isa QuoteNode ? a.value : a
    left = any(st -> Meta.isexpr(st, :call) && val(st.args[1]) === fn, src.code)
    raises = any(st -> Meta.isexpr(st, :call) && val(st.args[1]) === Core.throw_methoderror, src.code)
    return left, raises
end

# (1) two cases, the rest raises: settled, at both policies
let ci = code(uncov, VA), r = row(ci, :g)
    @assert CC.ci_policy_facts(ci) "a method in a fully typed mode is compiled by facts"
    @assert bits(ci) == (true, true) "nothing left to dispatch: nortsite, nodyncall set ($(bits(ci)))"
    @assert r !== nothing && r.kind === CC.CR_FACT && length(r.targets) == 2 "the record reads the call settled, its two cases its targets: kind $(r === nothing ? nothing : r.kind)"
    @assert r.flags & CC.CRF_COVERING == 0 "the lookup does not cover the call"
    @assert optimized(uncov, VA, true, :g) == (false, true) "the code: the cases and MethodError in the rest, no call left"
end
let ci = code(plainuncov, VA)
    @assert !CC.ci_policy_facts(ci) && bits(ci)[2] "plain code: the same rule, nodyncall set"
    @assert optimized(plainuncov, VA, false, :g) == (false, true)
    rec, how = CC.call_record_on_demand(instance(plainuncov, VA), Base.get_world_counter(), false)
    @assert how === :same "the record made on demand describes the session's plain code: $how"
    r =[x for x in rec.rows if x.flags & CC.CRF_NESTED == 0 && x.callee !== Base.getproperty]
    @assert any(x -> x.kind === CC.CR_FACT && length(x.targets) == 2, r) "a record made on demand at the plain policy reads it settled"
end

# (2) a split of a union that no method takes: the case and MethodError in the rest
let ci = code(unionpart, VU), r = row(ci, :m)
    @assert bits(ci) == (true, true) "nothing left to dispatch ($(bits(ci)))"
    @assert r !== nothing && r.kind === CC.CR_FACT "the record reads the call settled: kind $(r === nothing ? nothing : r.kind)"
    @assert optimized(unionpart, VU, true, :m) == (false, true)
end

# (3) a match whose static parameters are unknown is no case: the rest is left to dispatch
let ci = code(sparams, VA), r = row(ci, :h)
    @assert !bits(ci)[2] "nodyncall cleared ($(bits(ci)))"
    @assert r !== nothing && !CC.cr_settled(r.kind) "the record leaves the call to dispatch: kind $(r === nothing ? nothing : r.kind)"
    @assert r.flags & CC.CRF_SPARAMS != 0
    @assert optimized(sparams, VA, true, :h)[1] "the code leaves a call of h"
end

# (4) more methods than inference splits: left to dispatch (a run-time site by facts, compiler §1.3)
let ci = code(many, VA)
    (rt, dyn) = bits(ci)
    @assert !(rt && dyn) "a fault: nortsite $rt, nodyncall $dyn"
    r = CC.call_record(ci)
    @assert any(x -> x.flags & CC.CRF_NESTED == 0 && x.callee === G111.k && !CC.cr_settled(x.kind), r.rows) "the record names the call not settled"
    @assert optimized(many, VA, true, :k)[1] "the code leaves a call of k"
end

# (5) matches at abstract signatures the session does not inline: no instance to invoke, so the session keeps the
# dynamic call; the record leaves it to dispatch. A closed build invokes the instances at the call's types and settles it
let ci = code(abstr, VA), r = row(ci, :a)
    @assert !bits(ci)[2] "nodyncall cleared ($(bits(ci)))"
    @assert r !== nothing && r.kind === CC.CR_DYNAMIC "the session's record leaves the call to dispatch: kind $(r === nothing ? nothing : r.kind)"
    @assert optimized(abstr, VA, true, :a)[1] "the session's code leaves a call of a"
    keep = CC.ClosedCheck(nothing)
    w = Base.get_world_counter()
    CC.closed_check(Any[instance(abstr, VA)], w, nothing; keep)
    rc = nothing
    for c in keep.codes
        CC.get_ci_mi(c).def.name === :abstr && (rc = row(c, :a))
    end
    CC.closed_drop!(keep, w)
    @assert rc !== nothing && CC.cr_settled(rc.kind) "a closed build's record settles it: kind $(rc === nothing ? nothing : rc.kind)"
end

# (6) a method at a set, not inlined: the same in a session
let ci = code(atset, VA), r = row(ci, :fill111)
    @assert !bits(ci)[2] "nodyncall cleared ($(bits(ci)))"
    @assert r !== nothing && !CC.cr_settled(r.kind) "the session's record leaves the call to dispatch: kind $(r === nothing ? nothing : r.kind)"
    @assert optimized(atset, VA, true, :fill111)[1] "the session's code leaves a call of fill111"
end

# (7) the edge: a method that meets the signature the lookup does not cover ends the code; the new code has three cases
let ci = code(uncov, VA)
    @eval G111 g(x::String) = 3
    @assert ci.max_world != typemax(UInt) "the code ends with the new method (its edge at the uncovered signature)"
    precompile(uncov, VA)
    ci2 = code(uncov, VA)
    @assert ci2 !== ci && bits(ci2) == (true, true)
    r = row(ci2, :g)
    @assert r !== nothing && r.kind === CC.CR_FACT && length(r.targets) == 3 "three cases now: $(r === nothing ? nothing : length(r.targets))"
end

println("n111_uncovered_lookup: OK")
