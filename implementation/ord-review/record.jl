# record.jl: a call into the frame's own cycle recorded as settled by a constant (row kind 7) while the code keeps the call, and who reads such a row.
# In each pair the callee's constant 0 is known before its fault is met, so the caller's row is made from effects that are still the best ones.
using TraitWorld; const CC = Base.Compiler; const SINK = Ref{Any}(0); const S = (Int, Vector{Any})
macro ft(ex); esc(:(eval(Base.pushmeta!($(QuoteNode(ex)), :fully_typed_warn)))); end
function show_(f, facts)
    mi = Base.method_instance(f, S); ci = CC.record_code_of(mi, nothing, facts); r = CC.call_record(ci); e = CC.decode_effects(ci.ipo_purity_bits)
    calls = [string(x.args[1] isa Core.CodeInstance ? x.args[1].def.def.name : x.args[1] isa Core.MethodInstance ? x.args[1].def.name : "call") for x in only(code_typed(f, S))[1].code if Meta.isexpr(x, :invoke)]
    println("  ", nameof(f), facts ? " by facts" : " plain", " ", ci.rettype, "; bits: dispatch ", !CC.is_nodyncall(e), ", run-time site ", !CC.is_nortsite(e), "; rows (pc, kind, below) ", r === nothing ? "no record" : [(Int(w.pc), Int(w.kind), Int(w.below)) for w in r.rows], r === nothing ? "" : "; shared answer $(CC.record_answer(r)); settled_below $(CC.settled_below(r) == CC.SB_SETTLED)", "; plain code's invokes ", calls)
end
rep(f) = (r = fully_typed(f, S); println("  report on ", nameof(f), ": closed ", isfullytyped(r), ", in a session ", isfullytyped(r; session = true), ", session sites ", [s.call for s in r.session_sites]))
const FT = :fully_typed_warn
# A: both by facts, the fault in the caller. B: the caller has no fault; its callee gets one after its constant. C: B across the policies. D: B with a third function between. E: C, entered from the plain side
@ft fA(n::Int, v::Vector{Any}) = n <= 0 ? 0 : gA(n - 1, v);                              @ft gA(n::Int, v::Vector{Any}) = (SINK[] = v[1] + 1; fA(n, v))
@ft fB(n::Int, v::Vector{Any}) = (n <= 0 && return 0; gB(n - 1, v); SINK[] = v[1](1); 0); @ft gB(n::Int, v::Vector{Any}) = (fB(n, v); 0)
fC(n::Int, v::Vector{Any}) = (n <= 0 && return 0; gC(n - 1, v); SINK[] = v[1](1); 0);     @ft gC(n::Int, v::Vector{Any}) = (fC(n, v); 0)
fD(n::Int, v::Vector{Any}) = (n <= 0 && return 0; gD(n - 1, v); SINK[] = v[1](1); 0);     @ft hD(n::Int, v::Vector{Any}) = (fD(n, v); 0); @ft gD(n::Int, v::Vector{Any}) = (hD(n, v); 0)
@ft fE(n::Int, v::Vector{Any}) = (n <= 0 && return 0; gE(n - 1, v); SINK[] = v[1](1); 0); gE(n::Int, v::Vector{Any}) = (fE(n, v); 0); @ft hE(n::Int, v::Vector{Any}) = (gE(n, v); 0)
for (nm, fs, fc) in (("A", (fA, gA), (true, true)), ("B", (fB, gB), (true, true)), ("C", (fC, gC), (false, true)), ("D", (fD, hD, gD), (false, true, true)), ("E", (fE, gE, hE), (true, false, true)))
    println(nm); foreach(f -> precompile(f, S), fs); foreach(show_, fs, fc); for (f, x) in zip(fs, fc); x && rep(f); end
end
