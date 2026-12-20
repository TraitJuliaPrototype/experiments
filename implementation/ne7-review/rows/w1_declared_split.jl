# W1 (the review of ne7, 2026-12-21): a declared function of another fully typed package, called at a union whose String
# split raises a MethodError inside Julia's code (`Int(x)`, `convert(Int, ::String)` in it): the declaration types the call, which
# is not read per split; the other package's residual (rule 14) is carried up
(id = "W1", way = "another package's declared function at a Union{Int, String}: the String split raises inside", finding = "the review of ne7", expect = :refuse,
 package = raw"""
module R7_PD1
using TraitWorld
@enforce_fully_typed @trait_module
export w1d
@declare w1d(x::T)::Int where {T}
w1d(x::T) where {T} = Int(x)
end
module R7_P1
using TraitWorld
using ..R7_PD1
@enforce_fully_typed @trait_module
export w1
function w1(x::Int)::Int
    y = x > 0 ? "one" : x
    return w1d(y)
end
end
""",
 program = raw"""
module R7_ProgW1; using ..R7_P1; main(args::Vector{String}) = w1(length(args) + 1); end
""",
 check = (:holds, "try R7_P1.w1(1) == 1 catch; false end"))
