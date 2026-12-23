# J15 (finding 482): K37 where the first elements decide: no run compares a String and an Int
(id = "J15", way = "K37 where the first elements decide: no run compares a String and an Int", finding = "ne9's review, 482", expect = :pass,
 package = raw"""
module N9_J15
using TraitWorld
@enforce_fully_typed @trait_module
export j15
function j15(x::Int)::Int
    isless((0, "a"), (1, 2))
    return 0
end
end
""",
 program = raw"""
module N9_ProgJ15; using ..N9_J15; main(args::Vector{String}) = j15(length(args)); end
""",
 check = (:holds, "(N9_J15.j15(1); true)"))
