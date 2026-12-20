# E6C1 (stage ne6, F3's pattern at an open value): an own function given to `Core.finalizer` at a value whose type holds
# the stand-in, its body a call no method takes
(id = "E6C1", way = "an own function given to Core.finalizer at an open value: its frame's fault", finding = "stage ne6, open issue 341", expect = :refuse,
 package = raw"""
module E6_C1
using TraitWorld
@enforce_fully_typed @trait_module
export e6c1, CellC1
mutable struct CellC1{X}
    n::Int
    x::X
end
finc1(c::CellC1) = (c.n + "one"; nothing)
function e6c1(c::CellC1{T})::Int where {T}
    Core.finalizer(finc1, c)
    return c.n
end
end
""",
 program = raw"""
module E6_ProgC1; using ..E6_C1; main(args::Vector{String}) = e6c1(CellC1(length(args), 1.0)); end
""",
 check = (:holds, "try E6_C1.finc1(E6_C1.CellC1(1, 1.0)); true catch; false end"))
