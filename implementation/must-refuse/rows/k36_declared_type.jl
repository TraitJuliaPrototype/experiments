# K36 (finding 482): a declared function of Julia's whose method raises a MethodError at every run: Int < Int
(id = "K36", way = "a declared function of Julia's whose method raises a MethodError at every run: Int < Int", finding = "ne9's review, 482", expect = :refuse,
 package = raw"""
module N9_K36
using TraitWorld
@enforce_fully_typed @trait_module
export k36
function k36(x::Int)::Int
    Int < Int
    return 0
end
end
""",
 program = raw"""
module N9_ProgK36; using ..N9_K36; main(args::Vector{String}) = k36(length(args)); end
""",
 check = (:holds, "try N9_K36.k36(1); true catch e; !(e isa MethodError) end"))
