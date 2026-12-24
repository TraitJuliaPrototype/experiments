# CD21 (chk2): an operation of a trait whose box forwards nothing: the code after it raises
(id = "CD21", way = "an operation of a trait whose box forwards nothing: the code after it raises", finding = "chk2", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CD21
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(x::X)::Float64 where {X <: ConvertsTo{Float64}}
    return convert(Float64, x) * "a"
end
end
""",
 check = (:holds, raw"""try N_CD21.g(Int32(1)); true catch; false end"""))
