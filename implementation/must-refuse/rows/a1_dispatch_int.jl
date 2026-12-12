# A1 (the Fable review of 2026-12-11, finding 1, probe A1): dispatch at an owner-only function with a second method at a
# concrete type. At the stand-in `helper(x)` takes the call; at `T = Int` `helper(::Int)` does, and its `String` is
# converted to `T`.
(id = "A1", way = "dispatch: an owner-only helper's second method, at Int", finding = "1 (A1)", expect = :refuse,
 package = raw"""
module MR_PA1
using TraitWorld
@enforce_fully_typed @trait_module
export pick
helper(x) = x
helper(x::Int) = "an int"
function pick(x::T)::T where {T}
    return helper(x)
end
end
""",
 program = raw"""
module MR_ProgA1; using ..MR_PA1; main(args::Vector{String}) = pick(length(args)); end
""",
 check = (:fully_typed, :MR_ProgA1))
