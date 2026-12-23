# K35 (finding 451): K33 with a union written: one split raises
(id = "K35", way = "K33 with a union written: one split raises", finding = "ne9, 451", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K35
using TraitWorld
@enforce_fully_typed @trait_module
export k35
function k35(x::Int)::Int
    y = x > 0 ? string(x) : x; invoke(push!, Tuple{Vector{Int},Any}, Int[], y)
    return 0
end
end
""",
 program = raw"""
module N9_ProgK35; using ..N9_K35; main(args::Vector{String}) = k35(length(args)); end
""",
 check = (:holds, "try N9_K35.k35(1); true catch e; !(e isa MethodError) end"))
