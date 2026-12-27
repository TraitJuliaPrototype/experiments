# project: TraitWorld
# Gate (compiler §4.9; E-1017): the join of two types is the same before and after a membership, so the element type of a literal does
# not change with what is loaded. (`==` at the top level is a subtype question both ways, and does change: `n45`, `../w155b/gate_d11.jl`.)
using TraitWorld
@trait X begin; end
struct S end; struct S2 end
struct D <: X end; @implement X D
struct P{T} end
const U = Union{X,S}
const ts = Any[S, S2, D, X, U, Tuple{S}, Tuple{X}, Tuple{U}, P{U}, P{X}, Vector{S}, Type{S}, Union{S,Nothing}]
all_joins() = Any[typejoin(a, b) for a in ts for b in ts]
j = all_joins()
@implement X S; @implement X S2
@assert (@invokelatest S() isa X)
@assert all(map(===, j, @invokelatest(all_joins())))
println("n406_a_join_ignores_memberships: OK")
