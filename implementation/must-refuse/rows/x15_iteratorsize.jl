# X15 (the review of FT-S1; choice 1): a Holy trait of Base (`IteratorSize`) selects the package's own method. At the
# stand-in `IteratorSize` is `HasLength()`; at a generator it is `HasShape{1}()`, and `_len(::IteratorSize, x)` runs,
# a method no reading reaches.
(id = "X15", way = "Base's trait function selects the package's other method", finding = "FT-S1 review (choice 1)", expect = :refuse,
 package = raw"""
module MR_PX15
using TraitWorld
@enforce_fully_typed @trait_module
export countit
only_int(a::Int) = a
_len(::Base.HasLength, x) = 1
_len(::Base.IteratorSize, x) = only_int(x)
function countit(x::T)::Int where {T}
    return _len(Base.IteratorSize(T), x)
end
end
""",
 program = raw"""
module MR_ProgX15; using ..MR_PX15; main(args::Vector{String}) = countit(s for s in args); end
""",
 check = (:fully_typed, :MR_ProgX15))
