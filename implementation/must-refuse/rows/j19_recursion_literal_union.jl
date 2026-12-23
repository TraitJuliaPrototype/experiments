# J19 (finding 455): J17 with a declared union result and none declared
(id = "J19", way = "J17 with a declared union result and none declared", finding = "ne9, 455", expect = :pass,
 package = raw"""
module N9_J19
using TraitWorld
@enforce_fully_typed @trait_module
export j19
f(n::Int, s::Symbol)::Union{Int,String} = n <= 0 ? "a" : (y = f(n - 1, :a); y isa Int ? y + 1 : length(y))
g(n::Int, b::Bool) = n <= 0 ? (b ? 1 : 0) : g(n - 1, true) + 1
j19(x::Int)::Int = (y = f(x, :b); y isa Int ? y + g(x, false) : 0)
end
""",
 program = raw"""
module N9_ProgJ19; using ..N9_J19; main(args::Vector{String}) = j19(length(args)); end
""",
 check = (:holds, "(N9_J19.j19(3); true)"))
