# project: TraitWorld
# Gate (compiler §4.5, §4.9; E-1017): the join of two types, and `==` of two types, are the same before and after a membership, so the
# element type of a literal does not change with what is loaded. `==` agrees with `hash`: a union with a member is not its trait.
using TraitWorld
@trait X begin; end
struct S end; struct S2 end
struct D <: X end; @implement X D
struct P{T} end
const U = Union{X,S}
const ts = Any[S, S2, D, X, U, Tuple{S}, Tuple{X}, Tuple{U}, P{U}, P{X}, Vector{S}, Type{S}, Union{S,Nothing}]
all_joins() = Any[typejoin(a, b) for a in ts for b in ts]
all_equal() = Bool[a == b for a in ts for b in ts]
j, e = all_joins(), all_equal()
@implement X S; @implement X S2
@assert (@invokelatest S() isa X)
@assert all(map(===, j, @invokelatest(all_joins())))
@assert e == @invokelatest(all_equal())
@assert all(hash(a) == hash(b) for a in ts for b in ts if a == b)
@assert U != X && Tuple{U} != Tuple{X}
@assert get(Dict(Tuple{X} => 1), Tuple{U}, 0) == 0
println("n406_a_join_ignores_memberships: OK")
