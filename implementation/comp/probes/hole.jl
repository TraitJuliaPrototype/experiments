module P
using TraitWorld
@warn_not_fully_typed @trait_module
f1(a::K, b::K) where {K} = isless(a, b)
f2(ks::Vector{K}, k::K) where {K} = searchsortedfirst(ks, k)
f3(ks::Vector{K}) where {K} = sort(ks)
f4(ks::Vector{K}) where {K} = maximum(ks)
f5(ks::Vector{K}) where {K} = sum(ks)
f6(a::K, b::K) where {K} = a < b
const RUNS = [() -> f1(1im, 2im), () -> f2([1im], 2im), () -> f3([2im, 1im]), () -> f4([2im, 1im]), () -> f5(["a", "b"])]
end
