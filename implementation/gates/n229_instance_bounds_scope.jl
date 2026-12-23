# Gate (compiler §4.8, §5.5; findings 539, 541): an entry whose instance asks a bound (`PB{T} Vector{T}` with `PB{E<:R}`) is walked at the
# memberships its bound can rest on, and at no other: a membership in an unrelated set ends no code there. An answer "holds" that rests on
# a bound of the instance's field ends with the membership that made it hold. The cases: `../m510-review/`.
#     julia --project=<TraitWorld> n229_instance_bounds_scope.jl          fails on dc97afb3f2 and on 377500eb5a
# project: TraitWorld
using TraitWorld, Test
@trait Q; @trait R; @trait R2; @trait U; @trait PB{E<:R}; @trait Co{E}
struct HT end; struct A1 end; struct A2 end; struct W{T} end; struct Wv{T} end; struct Wd{T} end
struct Fi{T<:Q}; x::Int; end; struct Node{T}; v::Union{Nothing,Fi{T}}; end; struct Nv{T}; v::Union{Nothing,Fi{Vector{T}}}; end; struct Deep{T}; n::Vector{Node{T}}; end
call(f, x...) = Base.invokelatest(f, x...)
live(f) = (mi = only(methods(f)).specializations::Core.MethodInstance; mi.cache.max_world == typemax(UInt))
# what an unrelated membership ends
@implement PB{T} Vector{T} where {T}
@implement R A1
g(x::PB) = 1; g(x) = 2
c1() = g(Int[]); c2() = g(HT[]); c3() = Vector{HT} <: PB; c4() = g(A1[])
@test call(c1) == 2 && call(c2) == 2 && !call(c3) && call(c4) == 1
@implement U A2
@implement U Int
@implement Q A2
@test all(live, (c1, c2, c3, c4))
# what a membership at the bound changes: directly, through a family at the bound, through a set that joins it
@implement R HT
@test call(c2) == 1 && call(c3) && call(c1) == 2 && call(c4) == 1
c5() = Vector{Vector{A2}} <: PB; c6() = g(Vector{A2}[]); @test !call(c5) && call(c6) == 2
@implement R Vector{T} where {T<:R2}
@implement R2 A2
@test call(c5) && call(c6) == 1
@trait R3; struct A3 end; c7() = g(A3[]); @implement R3 A3
@test call(c7) == 2
@implement R R3
@test call(c7) == 1
# a bound of the instance's field, at any depth: before, with, and after the membership
@implement Co{Node{T}} W{T} where {T}
@implement Co{Nv{T}} Wv{T} where {T}
@implement Co{Deep{T}} Wd{T} where {T}
f() = W{HT} <: Co; fv() = Wv{HT} <: Co; fd() = Wd{HT} <: Co; i(x) = x isa Co; F = (f, fv, fd); late() = Wv{HT} <: Co
@test !any(call, F) && !call(i, W{HT}()) && !call(i, Wd{HT}())
w0 = Base.get_world_counter()
@implement Q Vector{T} where {T<:R2}
@implement Q HT
@implement R2 HT
h() = W{HT} <: Co; hv() = Wv{HT} <: Co; hd() = Wd{HT} <: Co; H = (h, hv, hd)
@test all(call, F) && all(call, H) && call(i, W{HT}()) && call(i, Wd{HT}())
delete_membership(R2, HT)
@test call(f) && call(h) && !call(fv) && !call(hv)
delete_membership(Q, HT)
@test !any(call, F) && !any(call, H) && !call(i, W{HT}()) && !call(i, Wd{HT}())
@test !any(k -> Base.invoke_in_world(w0, k), F) && !Base.invoke_in_world(w0, late) && !Base.invoke_in_world(w0, <:, W{HT}, Co)
println("n229_instance_bounds_scope: OK")
