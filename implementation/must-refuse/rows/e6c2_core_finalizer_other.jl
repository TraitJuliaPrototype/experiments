# E6C2 (stage ne6, F3's pattern): another owner's function given to `Core.finalizer` at a value no method of it takes
# (`close(::CellC2)`): the finalizer's call typed as any call is, an obligation no method takes
(id = "E6C2", way = "Julia's close given to Core.finalizer at a value it has no method for", finding = "stage ne6, open issue 341", expect = :refuse,
 package = raw"""
module E6_C2
using TraitWorld
@enforce_fully_typed @trait_module
export e6c2
mutable struct CellC2
    n::Int
end
function e6c2(x::Int)::Int
    c = CellC2(x)
    Core.finalizer(close, c)
    return c.n
end
end
""",
 program = raw"""
module E6_ProgC2; using ..E6_C2; main(args::Vector{String}) = e6c2(length(args)); end
""",
 check = (:holds, "try close(E6_C2.CellC2(1)); true catch; false end"))
