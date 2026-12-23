# Gate for finding 557: a value known as a singleton, asserted to be of a union with a set and then read as another member's: the code
# generator met the union with no value in it and crashed (signal 11).
#     julia --project=<TraitWorld> n235_ghost_in_a_union.jl          fails on c7ca8b0cfd (signal 11)
# project: TraitWorld
using TraitWorld, Test
@trait R; struct A; v::Int; end; struct S1 end; mutable struct Hx{V}; x::V; end
f(r) = (y = r.x::Union{R,A}; y isa A ? y.v : 0)
g(r) = (y = r.x::Union{R,A,Nothing}; y isa A ? y.v : 0)
call(f, x) = try Base.invokelatest(f, x) catch e; e isa TypeError ? :raises : rethrow() end
@test call(f, Hx(S1())) === :raises && call(f, Hx(A(3))) === 3 && call(f, Hx{Union{S1,A}}(A(3))) === 3 && call(f, Hx{Union{S1,A}}(S1())) === :raises
@test call(g, Hx(nothing)) === 0 && call(g, Hx(S1())) === :raises
@implement R S1
@test call(f, Hx(S1())) === 0 && call(f, Hx{Union{S1,A}}(S1())) === 0 && call(g, Hx(S1())) === 0
println("n235_ghost_in_a_union: OK")
