# E5A1 (stage ne5, 2026-12-20): an open callee whose bound is the module's own abstract type, its methods the module's own
(id = "E5A1", way = "an open callee whose bound is the module's own abstract type, its methods the module's own", finding = "stage ne5", expect = :refuse,
 package = raw"""
module N5_PE5A1
using TraitWorld
@enforce_fully_typed @trait_module
export e5a1, Cb5a
abstract type Cb5 end
struct Cb5a <: Cb5 end
(::Cb5a)(n::Int) = 1
function e5a1(f::F, x::Float64)::Int where {F <: Cb5}
    return f(x)
end
end
""",
 program = raw"""
module N5_ProgE5A1; using ..N5_PE5A1; main(args::Vector{String}) = e5a1(Cb5a(), 1.5 * length(args)); end
""",
 check = (:fully_typed, :N5_ProgE5A1))
