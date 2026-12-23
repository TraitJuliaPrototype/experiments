# K15 (findings 380, 355: another owner's call typed at the constants its caller knows): K14 with the entry that knows no constant first
(id = "K15", way = "K14 with the entry that knows no constant first", finding = "ne9, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K15
using TraitWorld
@enforce_fully_typed @trait_module
export k15
pick(t::Tuple{Int,String}, i::Int) = t[i]
function k15(x::Int)::Int
    v = Int[]
    push!(v, pick((x, "a"), x))
    return length(v)
end
function z15(x::Int)::Int
    v = Int[]
    push!(v, pick((x, "a"), 1))
    return length(v)
end
export z15
end
""",
 program = raw"""
module N9_ProgK15; using ..N9_K15; main(args::Vector{String}) = k15(length(args) + 2); end
""",
 check = (:holds, "try N9_K15.k15(2); true catch e; !(e isa MethodError) end"))
