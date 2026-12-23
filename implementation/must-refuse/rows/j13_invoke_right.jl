# J13 (finding 451): invoke of a method of Julia's that takes the values, a union among them
(id = "J13", way = "invoke of a method of Julia's that takes the values, a union among them", finding = "ne9, 451", expect = :pass,
 package = raw"""
module N9_J13
using TraitWorld
@enforce_fully_typed @trait_module
export j13
function j13(x::Int)::Int
    y = x > 0 ? 1.0 : x; invoke(push!, Tuple{Vector{Int},Any}, Int[], y)
    return 0
end
end
""",
 program = raw"""
module N9_ProgJ13; using ..N9_J13; main(args::Vector{String}) = j13(length(args)); end
""",
 check = (:holds, "(N9_J13.j13(1); true)"))
