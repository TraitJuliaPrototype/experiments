# R2: reflection. `isbitstype(T)` is false at the mutable stand-in.
(id = "R2", way = "reflection: isbitstype(T) decides a branch", finding = "§5 (the corpus)", expect = :refuse,
 package = raw"""
module MR_PR2
using TraitWorld
@enforce_fully_typed @trait_module
export bitsize
only_int(a::Int) = a
function bitsize(x::T)::Int where {T}
    return isbitstype(T) ? only_int(x) : 0
end
end
""",
 program = raw"""
module MR_ProgR2; using ..MR_PR2; main(args::Vector{String}) = bitsize(1.0 * length(args)); end
""",
 check = (:fully_typed, :MR_ProgR2))
