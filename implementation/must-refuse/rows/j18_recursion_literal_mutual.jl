# J18 (finding 455): J17 with two functions that call each other
(id = "J18", way = "J17 with two functions that call each other", finding = "ne9, 455", expect = :pass,
 package = raw"""
module N9_J18
using TraitWorld
@enforce_fully_typed @trait_module
export j18
p(n::Int, b::Bool)::Int = n <= 0 ? 0 : q(n - 1, true) + 1
q(n::Int, b::Bool)::Int = n <= 0 ? 1 : p(n - 1, false) + (b ? 1 : 2)
j18(x::Int)::Int = p(x, true)
end
""",
 program = raw"""
module N9_ProgJ18; using ..N9_J18; main(args::Vector{String}) = j18(length(args)); end
""",
 check = (:holds, "(N9_J18.j18(3); true)"))
