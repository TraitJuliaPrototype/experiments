# J2 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): a destructured tuple of two types, each part used at its type
(id = "J2", way = "a destructured tuple of two types, each part used at its type", finding = "ne8-locate, 355", expect = :pass,
 package = raw"""
module N8_J2
using TraitWorld
@enforce_fully_typed @trait_module
export j2
function j2(x::Int)::Int
    a, b = (x, string(x))
    v = Int[]
    push!(v, a)
    return length(v) + ncodeunits(b)
end
end
""",
 program = raw"""
module N8_ProgJ2; using ..N8_J2; main(args::Vector{String}) = j2(length(args)); end
""",
 check = (:holds, "N8_J2.j2(1) == 2"))
