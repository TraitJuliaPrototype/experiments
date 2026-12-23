# J1 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): two fields of two types, each read by its name and used at its type
(id = "J1", way = "two fields of two types, each read by its name and used at its type", finding = "ne8-locate, 355", expect = :pass,
 package = raw"""
module N8_J1
using TraitWorld
@enforce_fully_typed @trait_module
export j1
mutable struct Rec; n::Int; s::String; end
function j1(x::Int)::Int
    r = Rec(x, "a")
    v = Int[]
    push!(v, r.n)
    return length(v) + ncodeunits(r.s)
end
end
""",
 program = raw"""
module N8_ProgJ1; using ..N8_J1; main(args::Vector{String}) = j1(length(args)); end
""",
 check = (:holds, "N8_J1.j1(1) == 2"))
