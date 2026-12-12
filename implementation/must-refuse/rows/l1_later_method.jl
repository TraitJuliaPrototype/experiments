# L1 (finding 1, a reasoned case; T-180): the owner adds a more specific method of an owner-only function after the
# module's end. No entry that calls it is checked again.
(id = "L1", way = "a method added later by the owner, after the module's end", finding = "1 (reasoned), T-180", expect = :refuse,
 package = raw"""
module MR_PL1
using TraitWorld
@enforce_fully_typed @trait_module
export pickl
helper(x) = x
function pickl(x::T)::T where {T}
    return helper(x)
end
end
""",
 after = raw"""
@eval MR_PL1 helper(x::Int) = "an int"
""",
 program = raw"""
module MR_ProgL1; using ..MR_PL1; main(args::Vector{String}) = pickl(length(args)); end
""",
 check = (:fully_typed, :MR_ProgL1))
