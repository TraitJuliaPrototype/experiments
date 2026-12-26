# P17: Union{T, Nothing} as "a T or none" in generic code. The check passes it at an opaque T; at T = Union{Int,Nothing}
# the two cases are one.
include("common.jl")
mod("P17 the package", quote
module Opt
using TraitWorld
@enforce_fully_typed @trait_module
export lookup, found, getor
function lookup(v::Vector{T}, i::Int)::Union{T, Nothing} where {T}; i <= length(v) ? v[i] : nothing; end
function found(v::Vector{T}, i::Int)::Bool where {T}; lookup(v, i) !== nothing; end
function getor(v::Vector{T}, i::Int, d::T)::T where {T}; x = lookup(v, i); x === nothing ? d : x; end
end
end)
using .Opt
verdicts(Opt)
tr(() -> (found([1], 1), found([1], 2)), "found at Vector{Int}: in range, out of range")
tr(() -> (found(Union{Int, Nothing}[nothing], 1), found(Union{Int, Nothing}[nothing], 2)), "found at Vector{Union{Int,Nothing}}: the same two")
tr(() -> getor(Union{Int, Nothing}[nothing], 1, 7), "getor(…, 1, 7): the stored nothing or the default")
