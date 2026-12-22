# J8 (findings 380, 355: another owner's call typed at the constants its caller knows): a call two methods take, each at the constant index
(id = "J8", way = "a call two methods take, each at the constant index", finding = "ne9, 355", expect = :pass,
 package = raw"""
module N9_J8
using TraitWorld
@enforce_fully_typed @trait_module
export j8
function j8(x::Int)::Int
    p = x > 0 ? (x, "a") : (x => "b")
    v = String[]
    push!(v, p[2])
    return length(v)
end
end
""",
 program = raw"""
module N9_ProgJ8; using ..N9_J8; main(args::Vector{String}) = j8(length(args)); end
""",
 check = (:holds, "N9_J8.j8(1) == 1"))
