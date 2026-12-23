# K18 (findings 380, 355: another owner's call typed at the constants its caller knows): every argument a constant: a constant global's field
(id = "K18", way = "every argument a constant: a constant global's field", finding = "ne9, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K18
using TraitWorld
@enforce_fully_typed @trait_module
export k18
mutable struct Rec; n::Int; s::String; end
const R = Rec(1, "a")
function k18(x::Int)::Int
    R.n = "one"
    return x
end
end
""",
 program = raw"""
module N9_ProgK18; using ..N9_K18; main(args::Vector{String}) = k18(length(args)); end
""",
 check = (:holds, "try N9_K18.k18(1); true catch e; !(e isa MethodError) end"))
