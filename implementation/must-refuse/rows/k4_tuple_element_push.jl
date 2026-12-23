# K4 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): a call no method takes at a tuple's element: t[2] a String pushed to a Vector{Int}
(id = "K4", way = "a call no method takes at a tuple's element: t[2] a String pushed to a Vector{Int}", finding = "ne8-locate, 355", expect = :refuse,
 package = raw"""
module N8_K4
using TraitWorld
@enforce_fully_typed @trait_module
export k4
function k4(x::Int)::Int
    t = (x, string(x))
    v = Int[]
    push!(v, t[2])
    return length(v)
end
end
""",
 program = raw"""
module N8_ProgK4; using ..N8_K4; main(args::Vector{String}) = k4(length(args)); end
""",
 check = (:holds, "try N8_K4.k4(1) == 0 catch; false end"))
