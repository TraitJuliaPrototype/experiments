# K10 (findings 380, 355: another owner's call typed at the constants its caller knows): a call two methods take, each raising at the constant
(id = "K10", way = "a call two methods take, each raising at the constant", finding = "ne9, 380", expect = :refuse,
 package = raw"""
module N9_K10A
using TraitWorld
@enforce_fully_typed @trait_module
export Rec, Rec2, put
mutable struct Rec; n::Int; s::String; end
mutable struct Rec2; n::Int; s::String; m::Int; end
put(r::Rec, s::Symbol, v::String) = setproperty!(r, s, v)
put(r::Rec2, s::Symbol, v::String) = setproperty!(r, s, v)
end
module N9_K10
using TraitWorld, ..N9_K10A
@enforce_fully_typed @trait_module
export k10
function k10(x::Int)::Int
    r = x > 0 ? Rec(x, "a") : Rec2(x, "a", 1)
    put(r, :n, "one")
    return 0
end
end
""",
 program = raw"""
module N9_ProgK10; using ..N9_K10; main(args::Vector{String}) = k10(length(args)); end
""",
 check = (:holds, "try N9_K10.k10(1); true catch e; !(e isa MethodError) end"))
