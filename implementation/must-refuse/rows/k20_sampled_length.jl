# K20 (findings 380, 355: another owner's call typed at the constants its caller knows): an entry of any number of arguments: what a constant makes of the sampled length holds at that length only
(id = "K20", way = "an entry of any number of arguments: what a constant makes of the sampled length holds at that length only", finding = "ne9, 380", expect = :refuse,
 package = raw"""
module N9_K20
using TraitWorld
@enforce_fully_typed @trait_module
export k20
function k20(a::Int...)::Int
    get((1, a...), 3, nothing) === nothing && return 1
    return only(push!(Int[], "x"))
end
end
""",
 program = raw"""
module N9_ProgK20; using ..N9_K20; main(args::Vector{String}) = k20(length(args), 2); end
""",
 check = (:holds, "try N9_K20.k20(1, 2); true catch e; !(e isa MethodError) end"))
