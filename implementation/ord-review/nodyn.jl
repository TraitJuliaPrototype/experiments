# nodyn.jl <run|pre|calc>: a fresh copy of Random's DSFMT: type, effects (0x40000 = a call left to dispatch) and flags of the fold's instances
using Random; const DS = joinpath(Sys.STDLIB, "Random/src/DSFMT.jl"); mode = ARGS[1]
module X end; Base.include(X, DS); const D = X.DSFMT
mode == "run" && Base.invokelatest(() -> D.powxmod(big(10), D.GF2X(big(2)^20 + 1))); mode == "pre" && precompile(D.powxmod, (BigInt, D.GF2X)); mode == "poly" && precompile(D.dsfmt_jump, (D.DSFMT_state, BigInt)); mode == "calc" && precompile(D.calc_jump, (BigInt,))
fl(mi) = (c = isdefined(mi, :cache) ? mi.cache : nothing; r = String[]; while c !== nothing; push!(r, string(c.rettype, " ", string(c.ipo_purity_bits, base=16), " ", string(c.flags, base=16))); c = isdefined(c, :next) ? c.next : nothing; end; join(r, ","))
for f in (D.powxmod, Base._foldl_impl, Base.foldl_impl), m in methods(f), mi in Base.specializations(m); s = string(mi.specTypes); occursin("X.DSFMT", s) && println(mode, " ", nameof(f), " ", fl(mi)); end
