# E5B1 (stage ne5, 2026-12-20): the module's closure given to Base's map over a Vector of the open type
(id = "E5B1", way = "the module's closure given to Base's map over a Vector of the open type", finding = "stage ne5", expect = :refuse,
 package = raw"""
module N5_PE5B1
using TraitWorld
@enforce_fully_typed @trait_module
export e5b1
hc5(y::Integer) = 2
function e5b1(v::Vector{T})::Int where {T}
    return sum(map(y -> hc5(y), v))
end
end
""",
 program = raw"""
module N5_ProgE5B1; using ..N5_PE5B1; main(args::Vector{String}) = e5b1([1.5 * length(args)]); end
""",
 check = (:fully_typed, :N5_ProgE5B1))
