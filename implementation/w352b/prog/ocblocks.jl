# w352b (E-740): 364 at what an ended block alone holds: each block makes an opaque closure whose body folds a failing member
# and one with a passing member, calls both, with a collection before. As gcblocks.jl fail. `ocblocks.jl <N>`
using RP
using RP: run0, run1, nspf, nspg
const N = parse(Int, ARGS[1]); bad = 0
for k in 1:N
    r = Core.eval(Main, :(let s = 0; for j in 1:3; s += j; end; GC.gc(false)
        f = Base.Experimental.@opaque () -> nspf(Val($k)); g = Base.Experimental.@opaque (x) -> nspg(Val($k)) + x
        (s, run0(f), run1(g, $k)); end))
    r isa Tuple{Int, String, String} && r[1] == 6 && startswith(r[2], "raised Impl") && r[3] == string(k + 2) && continue
    global bad += 1; bad <= 3 && println("ocblocks: WRONG at ", k, ": ", repr(r))
end
println("ocblocks: ", N, " blocks, wrong ", bad)
