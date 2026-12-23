# J17 (finding 455): a recursive call with a literal: its frame's result is not known where it is inferred
(id = "J17", way = "a recursive call with a literal: its frame's result is not known where it is inferred", finding = "ne9, 455", expect = :pass,
 package = raw"""
module N9_J17
using TraitWorld
@enforce_fully_typed @trait_module
export j17
f(n::Int, b::Bool)::Int = n <= 0 ? (b ? 1 : 0) : f(n - 1, true) + 1
j17(x::Int)::Int = f(x, false)
end
""",
 program = raw"""
module N9_ProgJ17; using ..N9_J17; main(args::Vector{String}) = j17(length(args)); end
""",
 check = (:holds, "(N9_J17.j17(3); true)"))
