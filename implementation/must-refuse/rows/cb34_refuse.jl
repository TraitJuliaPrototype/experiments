# CB34 (chk1): a method at a union of types beside one at a member of the union, which returns another type
(id = "CB34", way = "a method at a union of types beside one at a member of the union, which returns another type", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB34
using TraitWorld
@enforce_fully_typed @trait_module
export g
a(x::Vector{T}) where {T} = 1
a(x::Vector{<:Union{Missing, Number}}) = 2
a(x::Vector{Missing}) = "a"
function g(x::Vector{T})::Int where {T}
    return a(x)
end
end
""",
 check = (:holds, raw"""try N_CB34.g([missing]); true catch; false end"""))
