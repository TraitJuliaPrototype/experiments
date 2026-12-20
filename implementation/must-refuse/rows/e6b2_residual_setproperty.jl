# E6B2 (stage ne6, F2's pattern at an open value): Julia's `setproperty!` at the bound, every run raising
# (`c.n = "unset"` at `n::Int` of a `Cell{T}`): the residual's result `Union{}` read by the raise rule
(id = "E6B2", way = "a residual at an open value Julia types Union{} (setproperty! of a String to an Int field)", finding = "stage ne6, open issue 340", expect = :refuse,
 package = raw"""
module E6_B2
using TraitWorld
@enforce_fully_typed @trait_module
export e6b2, CellB2
mutable struct CellB2{X}
    n::Int
    x::X
end
function e6b2(c::CellB2{T})::Int where {T}
    c.n > 0 && (c.n = "unset")
    return c.n
end
end
""",
 program = raw"""
module E6_ProgB2; using ..E6_B2; main(args::Vector{String}) = e6b2(CellB2(length(args) + 1, 1.0)); end
""",
 check = (:holds, "try E6_B2.e6b2(E6_B2.CellB2(1, 1.0)) == 1 catch; false end"))
