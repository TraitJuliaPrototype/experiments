# Z7n (the review of FT-S3, hole 2's control): Z7 without the plain module that primes Julia's cache. The verdict of the
# check must not depend on what the session inferred before it (Julia's own image may already hold the instance).
# Run it alone (`run.jl Z7n`): in a full run it follows Z7 in the same process, and Z7 primes the same method instance.
(id = "Z7n", way = "Z7 without the cache primed (the verdict must not depend on the cache)", finding = "FT-S3 review, hole 2", expect = :refuse,
 package = raw"""
module MR_PZ7nS
export PV7n
struct PV7n <: AbstractVector{Int} end
Base.size(::PV7n) = (0,)
Base.getindex(::PV7n, i::Int) = 0
Base.ndims(::PV7n) = 2
end
module MR_PZ7n
using TraitWorld, ..MR_PZ7nS
@enforce_fully_typed @trait_module
export dims7n
struct H7n; a::AbstractVector{Int}; end
g7n(s::String) = 1
function dims7n(x::Int)::Int
    h = H7n(x > 0 ? [x] : PV7n())
    return ndims(h.a) == 1 ? 1 : g7n(x)
end
end
""",
 check = (:holds, "false"))
