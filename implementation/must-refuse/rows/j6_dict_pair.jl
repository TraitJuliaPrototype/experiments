# J6 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): a pair destructured in a loop over a Dict
(id = "J6", way = "a pair destructured in a loop over a Dict", finding = "ne8-locate, 355", expect = :pass,
 package = raw"""
module N8_J6
using TraitWorld
@enforce_fully_typed @trait_module
export j6
function j6(x::Int)::Int
    d = Dict{String,Int}("a" => x)
    v = Int[]
    for (k, y) in d
        push!(v, y)
    end
    return length(v)
end
end
""",
 program = raw"""
module N8_ProgJ6; using ..N8_J6; main(args::Vector{String}) = j6(length(args)); end
""",
 check = (:holds, "N8_J6.j6(1) == 1"))
