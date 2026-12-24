# CD18 (chk2): a field that no type under the bound has
(id = "CD18", way = "a field that no type under the bound has", finding = "chk2", expect = :refuse,
 package = raw"""
module N_CD18
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(v::Vector{T})::Int where {T}
    return (v.a; 1)
end
end
""",
 check = (:holds, raw"""try N_CD18.g([1]); true catch; false end"""))
