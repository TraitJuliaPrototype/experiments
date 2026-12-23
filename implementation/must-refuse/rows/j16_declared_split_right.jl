# J16 (finding 482): a declared function of Julia's at a union each split of which it takes
(id = "J16", way = "a declared function of Julia's at a union each split of which it takes", finding = "ne9's review, 482", expect = :pass,
 package = raw"""
module N9_J16
using TraitWorld
@enforce_fully_typed @trait_module
export j16
function j16(x::Int)::Int
    y = x > 0 ? 2.0 : 1; isless((y,), (1,))
    return 0
end
end
""",
 program = raw"""
module N9_ProgJ16; using ..N9_J16; main(args::Vector{String}) = j16(length(args)); end
""",
 check = (:holds, "(N9_J16.j16(1); true)"))
