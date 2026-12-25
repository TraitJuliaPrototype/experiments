module PkB
using TraitWorld
@enforce_fully_typed @trait_module
export Vec, mk, Own
struct Own; end
struct Vec{T} <: AbstractVector{T}; a::Vector{T}; end
Base.size(v::Vec{T}) where {T} = size(v.a)
function Base.getindex(v::Vec{T}, i::Int)::T where {T}
return v.a[i]
end
mk()::Vec{Int} = Vec{Int}([1])
Base.isempty(v::Union{Vec{Int}, Own}) = v isa Own ? true : missing
end
