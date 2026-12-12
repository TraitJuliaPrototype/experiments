# X12 (the review of FT-S1; choice 4): an `isa` the check cannot follow (`Tuple`: no stand-in stands under it) is only
# listed, not a fault.
(id = "X12", way = "an isa the check cannot follow: x isa Tuple", finding = "FT-S1 review (choice 4)", expect = :refuse,
 package = raw"""
module MR_PX12
using TraitWorld
@enforce_fully_typed @trait_module
export lenof
only_str(s::String) = 1
function lenof(x::T)::Int where {T}
    return x isa Tuple ? only_str(x) : 0
end
end
""",
 program = raw"""
module MR_ProgX12; using ..MR_PX12; main(args::Vector{String}) = lenof((string(length(args)),)); end
""",
 check = (:fully_typed, :MR_ProgX12))
