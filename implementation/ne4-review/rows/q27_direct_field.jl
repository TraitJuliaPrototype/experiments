# Q27 (the review of ne4, 2026-12-20): Q26's control, the field read at the stand-in itself (default deny refuses it)
(id = "Q27", way = "Q26's control: the own callee at the stand-in itself", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P27
using TraitWorld
@enforce_fully_typed @trait_module
export q27
gq27(y) = (getfield(y, :num); 2)
function q27(x::T, k::Int)::Int where {T}
    return gq27(x)
end
end
""",
 program = raw"""
module Q4_ProgQ27; using ..Q4_P27; main(args::Vector{String}) = q27(1.5, length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ27))
