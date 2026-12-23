# Are the two kinds of "real error" of round 1 real? The round's own source (be340445), run.     SETTING=off julia real.jl
using TraitWorld
using TraitWorld.TraitBase
Base.include(Main, joinpath(@__DIR__, "tmp-r1trait.jl"))          # git show be340445:./containers/trait.jl
f(g) = try string(g()) catch e; first(sprint(showerror, e), 200) end
less = Dynamic{TraitWorld.Callable{Tuple{Int,Int},Bool}}(isless)
v = [3, 1, 2]
println("heapify! at a Vector: ", f(() -> (TraitHeaps.heapify!(v, isless); v)))
println("heapify! at its box:  ", f(() -> TraitHeaps.heapify!(Dynamic{MutableIndexable{Int}}([3, 1, 2]), less)))
println("isheap at its box:    ", f(() -> TraitHeaps.isheap(Dynamic{Indexable{Int}}([3, 1, 2]), less)))
println("isheap at a tuple:    ", f(() -> TraitHeaps.isheap((1, 2, 3), less)))
struct M; x::Float64; end                                          # a number with a unit: `one(x)` at a value, no `one(M)`
Base.:+(a::M, b::M) = M(a.x + b.x); Base.:-(a::M, b::M) = M(a.x - b.x); Base.:-(a::M) = M(-a.x); Base.:*(a::M, b::M) = M(a.x * b.x)
Base.zero(::Type{M}) = M(0.0); Base.zero(::M) = M(0.0); Base.one(::M) = M(1.0)
println("M is Arithmetic: ", f(() -> Core.eval(Main, :(@implement Arithmetic M; Dynamic{Arithmetic}(M(1.0)) isa Dynamic))))
println("inc!(ct, :a) at M: ", f(() -> TraitCounters.inc!(TraitCounters.Accumulator{Symbol,M}(), :a)))
