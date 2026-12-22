# K14 (findings 380, 355: another owner's call typed at the constants its caller knows): a helper read at a constant by one entry and at none by the next: the constant's result is not the other's
(id = "K14", way = "a helper read at a constant by one entry and at none by the next: the constant's result is not the other's", finding = "ne9, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K14
using TraitWorld
@enforce_fully_typed @trait_module
export k14
pick(t::Tuple{Int,String}, i::Int) = t[i]
function a14(x::Int)::Int
    v = Int[]
    push!(v, pick((x, "a"), 1))
    return length(v)
end
function k14(x::Int)::Int
    v = Int[]
    push!(v, pick((x, "a"), x))
    return length(v)
end
export a14
end
""",
 program = raw"""
module N9_ProgK14; using ..N9_K14; main(args::Vector{String}) = k14(length(args) + 2); end
""",
 check = (:holds, "try N9_K14.k14(2); true catch e; !(e isa MethodError) end"))
