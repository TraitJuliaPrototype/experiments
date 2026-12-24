# CD23 (chk2): the same, right
(id = "CD23", way = "the same, right", finding = "chk2", expect = :pass,
 package = raw"""
module N_CD23
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(x::X)::Float64 where {X <: ConvertsTo{Float64}}
    return convert(Float64, x) * 2
end
end
""",
 check = (:holds, raw"""try N_CD23.g(Int32(1)) == 2.0 || error(); true catch; false end"""))
