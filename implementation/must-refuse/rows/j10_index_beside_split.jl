# J10 (findings 380, 355: another owner's call typed at the constants its caller knows): a tuple's constant index beside an element of a union
(id = "J10", way = "a tuple's constant index beside an element of a union", finding = "ne9, 355", expect = :pass,
 package = raw"""
module N9_J10
using TraitWorld
@enforce_fully_typed @trait_module
export j10
function j10(x::Int)::Int
    y = x > 0 ? x : 1.5
    t = (y, "a")
    v = String[]
    push!(v, t[2])
    return length(v)
end
end
""",
 program = raw"""
module N9_ProgJ10; using ..N9_J10; main(args::Vector{String}) = j10(length(args)); end
""",
 check = (:holds, "N9_J10.j10(1) == 1"))
