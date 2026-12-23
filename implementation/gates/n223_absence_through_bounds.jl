# Gate (compiler §4.8, §5.5; findings 510, 501, 502, 526, 528): compiled code that rests on "no membership holds" is dropped by a
# membership that makes one hold through a family's bound, at any depth and in any order; a meet of a method's signature rests
# on none; an answer "holds" ends with the element's membership, and does not reach an older world. The cases in full: `../m510/`.
#     julia --project=<TraitWorld> n223_absence_through_bounds.jl          fails on cbae4ae030
# project: TraitWorld
using TraitWorld, Test
@trait Q; @trait R; @trait R2; @trait S; @trait U; struct HT end; struct HU end
struct E{T<:Q}; x::Int; end; struct Fi{T<:Q}; x::T; end; struct ES{T<:S}; x::Int; end
const V = Vector; const BOX = Ref{Any}(nothing)
call(f, x...) = Base.invokelatest(f, x...); raises(f) = try call(f); false catch e; e isa TypeError || e isa MethodError || rethrow(); true end
# finding 510: the family first, then the element; two families deep; each way to ask
g() = V{HT} <: Q; f() = E{V{HT}}; i(x) = x isa Q; d(::Q) = 1; d(::Any) = 2; m(x) = d(x); u() = Tuple{V{HT},Int} <: Tuple{Union{Q,Int},Int}
g2() = V{V{HU}} <: S; f2() = ES{V{V{HU}}}
late() = V{HT} <: Q; hf() = hasmethod(only1, Tuple{V{HT}}); only1(::Q) = 1
@test !call(g) && raises(f) && !call(i, HT[]) && call(m, HT[]) == 2 && !call(u) && !call(g2) && raises(f2) && !call(hf)
@implement Q V{T} where {T<:R}
@implement S V{T} where {T<:U}
@test !call(g) && raises(f) && !call(i, HT[]) && call(m, HT[]) == 2
w0 = Base.get_world_counter()
@implement R HT
@implement U V{T} where {T<:R2}
@implement R2 HU
@test call(g) && call(f) === Core.eval(Main, :(E{V{HT}})) && call(i, HT[]) && call(m, HT[]) == 1 && call(u) && call(hf)
@test call(g2) && call(f2) === Core.eval(Main, :(ES{V{V{HU}}}))
@test !Base.invoke_in_world(w0, g) && !Base.invoke_in_world(w0, i, HT[]) && Base.invoke_in_world(w0, m, HT[]) == 2
# finding 526: the answer "holds" rests on the element's membership too
@test call(late) && !Base.invoke_in_world(w0, late)
delete_membership(R, HT); @test !call(late) && !call(g) && !call(i, HT[]) && call(m, HT[]) == 2
# findings 501, 502: the meet of a signature that applies a bound type, before the membership
struct HW end
h(::Type{T}, y::Fi{T}) where {T} = 1; h2(::Type{T}, y::V{Fi{T}}) where {T} = 1
c() = h(HW, BOX[]); c2() = h2(HW, BOX[]); BOX[] = 2.0; @test raises(c) && raises(c2)
@implement Q HW
BOX[] = Core.eval(Main, :(Fi{HW}(HW()))); @test call(c) == 1
BOX[] = Core.eval(Main, :(Fi{HW}[])); @test call(c2) == 1
# a tuple of members; a type test and `===` that codegen decides by a meet (finding 528)
@trait Q5; @trait R5; struct H5 end; mutable struct M5; x::Int; end; @implement R5 HU
t5() = Tuple{H5} <: Q5; i5(x::Tuple{Union{HU,H5},Int}) = x isa Tuple{R5,Int}; @noinline e5(@nospecialize(x::R5), y::Vector{M5}) = x === y[1]
m5 = M5(1); @test !call(t5) && !call(i5, (H5(), 1)) && !call(e5, HU(), [m5])
@implement Q5 Tuple{R5}
@implement R5 H5
@implement R5 M5
@test call(t5) && call(i5, (H5(), 1)) && call(e5, m5, [m5])
println("n223_absence_through_bounds: OK")
