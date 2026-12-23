# One small loop: the original, the port through its plain layer, the port called directly.     SETTING=off julia speed.jl
using TraitWorld, Random
include("../paths.jl")
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
module Orig
module DataStructures
using Base: lt, Ordering, ForwardOrdering, Forward, ReverseOrdering, Reverse
include(joinpath(Main.DS, "src/accumulator.jl")); include(joinpath(Main.DS, "src/heaps.jl"))
end
end
quiet(() -> (include("../tier.jl"); include("trait.jl"); include("plain.jl")))
const O = Orig.DataStructures
const D = DataStructures; const TC = TraitCounters; const TH = TraitHeaps
best(f) = (f(); minimum(@elapsed(f()) for _ in 1:9) * 1e3)
Random.seed!(1); xs = rand(1:1000, 100_000); v = rand(Int, 100_000)
heap(M, v) = (h = M.BinaryHeap(Base.Order.Forward, copy(v)); s = 0; for _ in 1:20_000; x = pop!(h); push!(h, x ⊻ 1); s ⊻= x; end; s)
theap(less, v) = (h = TH.Heap(less, v); s = 0; for _ in 1:20_000; x = pop!(h); push!(h, x ⊻ 1); s ⊻= x; end; s)
p(a...) = println(join(a, "\t"))
p("ms, best of 9", "original", "plain layer", "trait layer", "trait layer, compiled_for")
p("counter, 100 000 Ints", (round(best(f), digits = 2) for f in (() -> O.counter(xs), () -> D.counter(xs), () -> TC.counter(xs), () -> TC.counter(compiled_for(xs))))...)
p("heap of 100 000, 20 000 pop!+push!", (round(best(f), digits = 2) for f in (() -> heap(O, v), () -> heap(D, v), () -> theap(isless, v), () -> theap(compiled_for(isless), v)))...)
p("allocations (bytes), counter", @allocated(O.counter(xs)), @allocated(D.counter(xs)), @allocated(TC.counter(xs)))
