# w352b (E-740): one block with 1, 20, 200 failing members, or passing ones: its compile and run in ms (the review's c201.sh). `c201.jl`
using RP
using RP: run1, nspf, nspg
blk(f, r) = Expr(:let, Expr(:block), Expr(:block, :(for i in 1:1; end), [:(run1($f, Val($k))) for k in r]...))
t(f, r) = (e = blk(f, r); t0 = time_ns(); Core.eval(Main, e); round((time_ns() - t0) / 1e6; digits = 1))
t(nspf, 1:1); t(nspg, 1:1)
println("c201: ms per block, failing uses 1: ", t(nspf, 2:2), ", 20: ", t(nspf, 101:120), ", 200: ", t(nspf, 1001:1200), "; passing 1: ", t(nspg, 2:2), ", 20: ", t(nspg, 101:120), ", 200: ", t(nspg, 1001:1200))
