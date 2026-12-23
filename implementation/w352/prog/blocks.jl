# w352 (E-708): the cost of 352's fix at top-level blocks: N blocks with a loop (each compiled as a thunk and inferred
# before it runs), evaluated one after another, with no trait package (`plain`: no member hook, so no copy of a block's
# source) or beside the library (`lib`: the hook installed, a copy per block). No member fails: nothing is inferred again.
#     julia [--project=<TraitWorld>] blocks.jl <plain|lib> [N]
const way = ARGS[1]
const N = length(ARGS) > 1 ? parse(Int, ARGS[2]) : 300
way == "lib" && @eval using TraitWorld
const R = Ref(0)
src = join(["let s = 0; for i in 1:$k; s += i * $k; end; R[] += s; end" for k in 1:N], "\n")
include_string(Main, "let s = 0; for i in 1:3; s += i; end; R[] += s; end")   # the first block compiles what every block uses
t0 = time_ns(); include_string(Main, src); t = (time_ns() - t0) / 1e6
println("blocks: $way: $N compiled top-level blocks in ", round(t; digits = 1), " ms (", round(1000 * t / N; digits = 1), " µs per block); sum ", R[])
