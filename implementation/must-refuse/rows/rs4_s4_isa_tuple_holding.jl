# RS4 (the review of the new engine, 2026-12-20; probe S4 of `../../ne-review/probes.jl`): (x, 1) isa Tuple{Int,Int}: a type holding a stand-in. Accepted by the bounds
# engine at ne3 a141563; the program at a type under the bound fails at run time.
(id = "RS4", way = "(x, 1) isa Tuple{Int,Int}: a type holding a stand-in", finding = "the review of the new engine, S4", expect = :refuse,
 package = raw"""
module RV_PS4
using TraitWorld
@enforce_fully_typed @trait_module
export rs4
function rs4(x::T)::Int where {T}
    z = (x, 1)
    if z isa Tuple{Int,Int}
        return "two ints"
    end
    return 1
end
end
""",
 program = raw"""
module RV_ProgS4; using ..RV_PS4; main(args::Vector{String}) = rs4(length(args)); end
""",
 check = (:fully_typed, :RV_ProgS4))
