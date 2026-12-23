# K19 (findings 380, 355: another owner's call typed at the constants its caller knows): the constant in a splatted tuple
(id = "K19", way = "the constant in a splatted tuple", finding = "ne9, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K19
using TraitWorld
@enforce_fully_typed @trait_module
export k19
mutable struct Rec; n::Int; s::String; end
function k19(x::Int)::Int
    r = Rec(x, "a")
    t = (:n, "one")
    setproperty!(r, t...)
    return 0
end
end
""",
 program = raw"""
module N9_ProgK19; using ..N9_K19; main(args::Vector{String}) = k19(length(args)); end
""",
 check = (:holds, "try N9_K19.k19(1); true catch e; !(e isa MethodError) end"))
