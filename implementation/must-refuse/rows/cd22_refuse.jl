# CD22 (chk2): the same, an operation the trait does not state
(id = "CD22", way = "the same, an operation the trait does not state", finding = "chk2", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CD22
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(x::X)::Int where {X <: ConvertsTo{Float64}}
    return convert(Int, x)
end
end
""",
 check = (:holds, raw"""try N_CD22.g(1.5); true catch; false end"""))
