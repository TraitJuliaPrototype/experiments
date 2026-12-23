module NTypes
using TraitWorld
export Q, A, B, HU, Hold, Tup, FAM
@trait Q
struct A; v::Int; end; struct B; v::Float64; end; struct HU; u::Union{A,B}; end; mutable struct Hold; q::Q; end; mutable struct Tup; t::Tuple{Union{A,B},Int}; end
@implement Q A
@trait FAM
@implement FAM Vector{T} where {T<:Union{AbstractFloat,Int}}      # finding 525, from an image
end
