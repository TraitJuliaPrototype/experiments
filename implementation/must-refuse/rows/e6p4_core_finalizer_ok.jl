# E6P4 (stage ne6, F3's must-pass side): an own function given to `Core.finalizer`, its body sound
(id = "E6P4", way = "an own function given to Core.finalizer, its body sound", finding = "stage ne6, open issue 341", expect = :pass,
 package = raw"""
module E6_P4
using TraitWorld
@enforce_fully_typed @trait_module
export e6p4
mutable struct CellP4
    n::Int
end
finp4(c::CellP4) = (c.n = 0; nothing)
function e6p4(x::Int)::Int
    c = CellP4(x)
    Core.finalizer(finp4, c)
    return c.n
end
end
""",
 program = raw"""
module E6_ProgP4; using ..E6_P4; main(args::Vector{String}) = e6p4(length(args)); end
""",
 check = (:fully_typed, :E6_ProgP4))
