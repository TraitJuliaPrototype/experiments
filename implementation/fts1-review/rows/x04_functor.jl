# X4 (the review of FT-S1): a callable struct of the package. `_dispatch_follows` takes a function or a type, not a
# callable instance: its second method is no test by dispatch.
(id = "X4", way = "dispatch: a callable struct's second method, at Int", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX4
using TraitWorld
@enforce_fully_typed @trait_module
export pickf
struct Helper end
(::Helper)(x) = x
(::Helper)(x::Int) = "an int"
const helper = Helper()
function pickf(x::T)::T where {T}
    return helper(x)
end
end
""",
 program = raw"""
module MR_ProgX4; using ..MR_PX4; main(args::Vector{String}) = pickf(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX4))
