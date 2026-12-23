# K17 (findings 380, 355: another owner's call typed at the constants its caller knows): the constant is the result of a call of Julia's at a constant
(id = "K17", way = "the constant is the result of a call of Julia's at a constant", finding = "ne9, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K17
using TraitWorld
@enforce_fully_typed @trait_module
export k17
mutable struct Rec; n::Int; s::String; end
function k17(x::Int)::Int
    r = Rec(x, "a")
    s = getfield((x, :n), 2)
    setproperty!(r, first((s, x)), "one")
    return 0
end
end
""",
 program = raw"""
module N9_ProgK17; using ..N9_K17; main(args::Vector{String}) = k17(length(args)); end
""",
 check = (:holds, "try N9_K17.k17(1); true catch e; !(e isa MethodError) end"))
