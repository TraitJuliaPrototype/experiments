module P
using TraitWorld, RingBuffers, Uncertain
@warn_not_fully_typed @trait_module
const R = RingBuffer{Measurement{Float64}}
const RUNS = [() -> Base.return_types(iterate, Tuple{R}), () -> Base.return_types(iterate, Tuple{R, Int}), () -> Base.return_types(getindex, Tuple{R, Int}),
 () -> Core.Compiler.return_type(iterate, Tuple{R}), () -> R <: Reiterable{Measurement{Float64}}, () -> rolling(weightedmean, [1.0 ± 0.1, 2.0 ± 0.1], 2)]
f1(xs::Vector{Measurement{Float64}}) = rolling(weightedmean, xs, 3)
end
