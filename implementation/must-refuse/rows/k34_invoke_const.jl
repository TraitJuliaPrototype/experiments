# K34 (finding 451): K33 at a constant: a field's name
(id = "K34", way = "K33 at a constant: a field's name", finding = "ne9, 451", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K34
using TraitWorld
@enforce_fully_typed @trait_module
export k34
mutable struct Rec; n::Int; s::String; end
export Rec
function k34(x::Int)::Int
    invoke(setproperty!, Tuple{Any,Symbol,Any}, Rec(x, "a"), :n, "one")
    return 0
end
end
""",
 program = raw"""
module N9_ProgK34; using ..N9_K34; main(args::Vector{String}) = k34(length(args)); end
""",
 check = (:holds, "try N9_K34.k34(1); true catch e; !(e isa MethodError) end"))
