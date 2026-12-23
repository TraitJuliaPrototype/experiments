# J4 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): a tuple's index
(id = "J4", way = "a tuple's index", finding = "ne8-locate, 355", expect = :pass,
 package = raw"""
module N8_J4
using TraitWorld
@enforce_fully_typed @trait_module
export j4
function j4(x::Int)::Int
    t = (x, string(x))
    v = Int[]
    push!(v, t[1])
    return length(v)
end
end
""",
 program = raw"""
module N8_ProgJ4; using ..N8_J4; main(args::Vector{String}) = j4(length(args)); end
""",
 check = (:holds, "N8_J4.j4(1) == 1"))
