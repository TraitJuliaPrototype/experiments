# K3 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): K1 with a union written: one split raises a MethodError
(id = "K3", way = "K1 with a union written: one split raises a MethodError", finding = "ne8-locate, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N8_K3
using TraitWorld
@enforce_fully_typed @trait_module
export k3
mutable struct Rec; n::Int; s::String; end
function k3(x::Int)::Int
    r = Rec(x, "a")
    y = x > 0 ? "one" : x
    r.n = y
    return r.n
end
end
""",
 program = raw"""
module N8_ProgK3; using ..N8_K3; main(args::Vector{String}) = k3(length(args) + 1); end
""",
 check = (:holds, "try N8_K3.k3(1) == 0 catch; false end"))
