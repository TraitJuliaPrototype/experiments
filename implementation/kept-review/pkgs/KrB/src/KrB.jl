# the review's package B, over A
module KrB
using TraitWorld, KrA
@noinline total(xs::Vector{Int}) = (s = 0; for x in xs; s += helper(x) + scale(x); end; s)
@noinline areas(xs::Vector{Square}) = (s = 0; for x in xs; s += area(x); end; s)
@noinline round_trip(n::Int) = KrA.pairs2(n) + KrA.chosen(n) + KrA.guarded(n) + KrA.wide(n) + KrA.has(n) + KrA.type_of(n) + KrA.makes(n)
@noinline text(n::Int) = string(n, " ", join([string(i) for i in 1:n], ","))
@noinline table(n::Int) = (d = Dict{String,Int}(); for i in 1:n; d[string(i)] = total([i]); end; sum(values(d)))
@noinline measure(x) = x isa Shape ? area(x) : 0
start(n::Int) = total(collect(1:n)) + areas([Square(n)]) + round_trip(n) + table(n) + measure(KrA.Lone(1)) + spare()
end
