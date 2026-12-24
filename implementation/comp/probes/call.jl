module P
using TraitWorld
using RingBuffers: RingBuffer
@warn_not_fully_typed @trait_module
g1(f::Callable{Tuple{X},R}, x::X) where {X,R} = R
g2(f::Callable{Tuple{Vector{X}},R}, x::X) where {X,R} = R
g3(f::Callable{Tuple{RingBuffer{X}},R}, x::X) where {X,R} = R
g4(f::Callable{Tuple{RingBuffer{X}},R}, x::X; k = 1) where {X,R} = R
h1(p::Pair{K,V}...) where {K<:Comparable,V} = K
h2(p::Pair{K,V}) where {K<:Comparable,V} = K
h3(p::Vector{Pair{K,V}}) where {K<:Comparable,V} = K
h4(p::K) where {K<:Comparable} = K
h5(p::K...) where {K<:Comparable} = K
const RUNS = [() -> g1(abs, 1.0), () -> g2(sum, 1.0), () -> g3(sum, 1.0), () -> g4(sum, 1.0), () -> g3(maximum, 1.0), () -> g3(length, 1.0),
  () -> h1("a" => 1.0, "b" => 2.0), () -> h1("a" => 1.0), () -> h2("a" => 1.0), () -> h3(["a" => 1.0]), () -> h4("a"), () -> h5("a", "b"),
  () -> Base.return_types(sum, Tuple{RingBuffer{Float64}}), () -> Base.promote_op(sum, RingBuffer{Float64}),
  () -> [K => K <: Comparable for K in (String, Int, Float64, Char, Symbol, Bool, SubString{String}, Tuple{Int,Int}, Rational{Int})]]
end
