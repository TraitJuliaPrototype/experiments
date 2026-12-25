module PkB
using TraitWorld
@enforce_fully_typed @trait_module
export Vec, mk, Own
struct Own; end
struct Vec{T} <: AbstractVector{T}; a::Vector{T}; end
Base.size(v::Vec{T}) where {T} = size(v.a)
mk()::Vec{Int} = Vec{Int}([1])
end
