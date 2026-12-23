# J14 (finding 451): invoke of a method of Julia's that raises on purpose, not reached
(id = "J14", way = "invoke of a method of Julia's that raises on purpose, not reached", finding = "ne9, 451", expect = :pass,
 package = raw"""
module N9_J14
using TraitWorld
@enforce_fully_typed @trait_module
export j14
function j14(x::Int)::Int
    x < 0 && invoke(sqrt, Tuple{Float64}, -1.0)
    return 0
end
end
""",
 program = raw"""
module N9_ProgJ14; using ..N9_J14; main(args::Vector{String}) = j14(length(args)); end
""",
 check = (:holds, "(N9_J14.j14(1); true)"))
