# CB33 (chk1): a method at one type of two variables returns the other's
(id = "CB33", way = "a method at one type of two variables returns the other's", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB33
using TraitWorld
@enforce_fully_typed @trait_module
export g
a(x::Vector{T}, y::Vector{S}) where {T, S} = Any[1]
a(x::Vector{Int}, y::Vector{Int}) = y
function g(x::Vector{T}, y::Vector{S})::Vector{T} where {T, S}
    return a(x, y)
end
end
""",
 check = (:holds, raw"""try N_CB33.g(["a"], [2.0]); true catch; false end"""))
