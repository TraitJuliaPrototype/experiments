# R7C (the review of ne5, 2026-12-20): at concrete types, another owner's function whose every method raises at the call
# (`push!` of a String to a `Vector{Int}`): an obligation typed by Julia's inference as `Union{}`, its branch dead
(id = "RV7C", way = "an obligation at concrete types that Julia types Union{} (push! of a String to Vector{Int}) in a branch", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P7C
using TraitWorld
@enforce_fully_typed @trait_module
export r7c
function r7c(x::Int)::Int
    v = Int[]
    x > 0 && push!(v, "one")
    return length(v)
end
end
""",
 program = raw"""
module R5_ProgR7C; using ..R5_P7C; main(args::Vector{String}) = r7c(length(args) + 1); end
""",
 check = (:holds, "try R5_P7C.r7c(1) == 0 catch; false end"))
