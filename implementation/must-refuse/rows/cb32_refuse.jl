# CB32 (chk1): a method at one member, undeclared, that returns another type there
(id = "CB32", way = "a method at one member, undeclared, that returns another type there", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB32
using TraitWorld
@enforce_fully_typed @trait_module
export g
a(x::Vector{T}) where {T} = x
a(x::Vector{Int}) = length(x) > 1 ? Int[] : Float64[]
function g(x::Vector{T})::Vector{T} where {T}
    return (y = a(x); y)
end
end
""",
 check = (:holds, raw"""try N_CB32.g([1]) isa Vector{Int} || error(); true catch; false end"""))
