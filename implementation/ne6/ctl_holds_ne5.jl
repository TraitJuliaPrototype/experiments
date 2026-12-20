# The control of the tripwire's own predicate (open issue 341; the review of ne5, F4): in this process the entry's
# predicate is ne5's (TraitWorld 333f358, `src/bounds.jl:139` to 192): "no stand-in" past depth 12 of a type, past depth
# 10 of a lattice element or a constant, at a tuple longer than 32, at a constant's fields (its type read alone), at a
# `Vararg` and at a value parameter. The engine's source is not changed; then corpus.jl. The rows ne5's predicate misses
# (RV1 to RV3, E6A1 to E6A4) must each give tripwire hits: the tripwire reads with a predicate of its own.
include(joinpath(@__DIR__, "ne5_holds.jl"))
include(joinpath(@__DIR__, "corpus.jl"))
