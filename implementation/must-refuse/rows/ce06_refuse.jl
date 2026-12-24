# CE6 (chk3): the method written for an abstract type of the package's elements
(id = "CE6", way = "the method written for an abstract type of the package's elements", finding = "chk3", expect = :refuse,
 package = raw"""
module N_CE6
using TraitWorld
@enforce_fully_typed @trait_module
export My, g
abstract type Ab end
struct My <: Ab; raw::Float64; end
export My
Base.length(v::Vector{<:Ab})::String = "a"
function g(v::Vector{T})::Int where {T}
    return length(v)
end
end
""",
 check = (:holds, raw"""try N_CE6.g([N_CE6.My(1.0)]); true catch; false end"""))
