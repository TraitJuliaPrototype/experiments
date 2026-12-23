# K16 (findings 380, 355: another owner's call typed at the constants its caller knows): the constant given to an own helper that writes the field
(id = "K16", way = "the constant given to an own helper that writes the field", finding = "ne9, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K16
using TraitWorld
@enforce_fully_typed @trait_module
export k16
mutable struct Rec; n::Int; s::String; end
function put(r::Rec, s::Symbol, v::String)
    setproperty!(r, s, v)
    return nothing
end
function k16(x::Int)::Int
    r = Rec(x, "a")
    put(r, :n, "one")
    return 0
end
end
""",
 program = raw"""
module N9_ProgK16; using ..N9_K16; main(args::Vector{String}) = k16(length(args)); end
""",
 check = (:holds, "try N9_K16.k16(1); true catch e; !(e isa MethodError) end"))
