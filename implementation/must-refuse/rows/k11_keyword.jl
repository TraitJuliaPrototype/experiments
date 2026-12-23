# K11 (findings 380, 355: another owner's call typed at the constants its caller knows): a keyword call: the constant is a keyword
(id = "K11", way = "a keyword call: the constant is a keyword", finding = "ne9, 380", expect = :refuse, reason = "every run raises", deviation = "T-215",
 package = raw"""
module N9_K11A
using TraitWorld
@enforce_fully_typed @trait_module
export Rec, put
mutable struct Rec; n::Int; s::String; end
put(r::Rec; field::Symbol, value) = setproperty!(r, field, value)
end
module N9_K11
using TraitWorld, ..N9_K11A
@enforce_fully_typed @trait_module
export k11
function k11(x::Int)::Int
    r = Rec(x, "a")
    put(r; field = :n, value = "one")
    return 0
end
end
""",
 program = raw"""
module N9_ProgK11; using ..N9_K11; main(args::Vector{String}) = k11(length(args)); end
""",
 check = (:holds, "try N9_K11.k11(1); true catch e; !(e isa MethodError) end"))
