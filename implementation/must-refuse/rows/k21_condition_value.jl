# K21 (findings 380, 355: another owner's call typed at the constants its caller knows): a comparison of types that no run fulfils: its value in the callee is false
(id = "K21", way = "a comparison of types that no run fulfils: its value in the callee is false", finding = "ne9, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K21
using TraitWorld
@enforce_fully_typed @trait_module
export k21
mutable struct Rec21; n::Int; s::String; end
function k21(x::Int)::Int
    y = x > 5 ? x : "a"
    r = Rec21(x, "a")
    setproperty!(r, ifelse(y isa Float64, :s, :n), "one")
    return r.n
end
end
""",
 program = raw"""
module N9_ProgK21; using ..N9_K21; main(args::Vector{String}) = k21(length(args)); end
""",
 check = (:holds, "try N9_K21.k21(1); true catch e; !(e isa MethodError) end"))
