# A6 (finding 1; ODECore's `enter_callbacks!`): dispatch at an owner-only helper whose second method is at `Tuple`, which
# no stand-in can stand under: the check cannot narrow to it, a fault.
(id = "A6", way = "dispatch: an owner-only helper's second method, at Tuple", finding = "1", expect = :refuse,
 package = raw"""
module MR_PA6
using TraitWorld
@enforce_fully_typed @trait_module
export count2
size2(x) = 1
size2(x::Tuple) = "a tuple"
function count2(x::T)::Int where {T}
    return size2(x)
end
end
""",
 program = raw"""
module MR_ProgA6; using ..MR_PA6; main(args::Vector{String}) = count2((length(args),)); end
""",
 check = (:fully_typed, :MR_ProgA6))
