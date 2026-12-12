# A5 (finding 1; ODECore's `enter_callbacks!`): dispatch at an owner-only helper whose second method is at an abstract
# family, `AbstractVector`.
(id = "A5", way = "dispatch: an owner-only helper's second method, at AbstractVector", finding = "1", expect = :refuse,
 package = raw"""
module MR_PA5
using TraitWorld
@enforce_fully_typed @trait_module
export count1
size1(x) = 1
size1(x::AbstractVector) = "many"
function count1(x::T)::Int where {T}
    return size1(x)
end
end
""",
 program = raw"""
module MR_ProgA5; using ..MR_PA5; main(args::Vector{String}) = count1(args); end
""",
 check = (:fully_typed, :MR_ProgA5))
