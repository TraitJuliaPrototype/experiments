# K33 (finding 451): invoke of a method of Julia's that raises a MethodError at every run
(id = "K33", way = "invoke of a method of Julia's that raises a MethodError at every run", finding = "ne9, 451", expect = :refuse,
 package = raw"""
module N9_K33
using TraitWorld
@enforce_fully_typed @trait_module
export k33
function k33(x::Int)::Int
    v = Int[]; invoke(push!, Tuple{Vector{Int},Any}, v, string(x))
    return 0
end
end
""",
 program = raw"""
module N9_ProgK33; using ..N9_K33; main(args::Vector{String}) = k33(length(args)); end
""",
 check = (:holds, "try N9_K33.k33(1); true catch e; !(e isa MethodError) end"))
