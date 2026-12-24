# CB96 (chk1): `sortperm` of the module's own type with a parameter, which has an `isless`; a branch for integers is not taken
(id = "CB96", way = "`sortperm` of the module's own type with a parameter, which has an `isless`; a branch for integers is not taken", finding = "chk1", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CB96
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct El{A}; x::A; end
export El
Base.isless(a::El, b::El)::Bool = false
function g(v::Vector{El{K}})::Vector{Int} where {K}
    return sortperm(v)
end
end
""",
 check = (:holds, raw"""try N_CB96.g([N_CB96.El(1), N_CB96.El(2)]) == [1, 2] || error(); true catch; false end"""))
