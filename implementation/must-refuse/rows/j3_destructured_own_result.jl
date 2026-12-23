# J3 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): a destructured result of the module's own function, its part given to an own function
(id = "J3", way = "a destructured result of the module's own function, its part given to an own function", finding = "ne8-locate, 355", expect = :pass,
 package = raw"""
module N8_J3
using TraitWorld
@enforce_fully_typed @trait_module
export j3
own(x::Int) = x + 1
pair(x::Int) = (x, string(x))
function j3(x::Int)::Int
    a, b = pair(x)
    return own(a) + ncodeunits(b)
end
end
""",
 program = raw"""
module N8_ProgJ3; using ..N8_J3; main(args::Vector{String}) = j3(length(args)); end
""",
 check = (:holds, "N8_J3.j3(1) == 3"))
