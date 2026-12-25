# Gate (stage ode, E-987, finding 781; traits §14.1): `f(x::N{L}) where {L}`, where `struct N{L <: Shape}` states `L`'s bound: `L` has that bound in the
# check. Code that asks more of `L` is refused as where the method writes the bound itself.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n298_variable_within_the_structs_bound.jl
include("ode_programs.jl")
const SHAPES = "S" => """
export Shape, area, Sq, N, total, first_of, P2, pick, Two, both, U3, u3
@trait Shape begin; area(s::Shape)::Float64; end
struct Sq; a::Float64; end
@implement Shape Sq begin; area(s) = s.a * s.a; end
struct N{L <: Shape}; l::L; end
total(x::N{L}) where {L} = area(x.l) + 1.0
struct P2{T, A <: AbstractVector{T}}; a::A; end
pick(p::P2{T, A}, i::Int) where {T, A} = p.a[i]
first_of(p::P2{T, A}) where {A, T} = pick(p, 1)
struct Two{L <: Shape, M <: Shape}; l::L; m::M; end
both(x::Two{L, L}) where {L} = area(x.l) + area(x.m)
struct U3{C <: Union{Int, Float64}}; c::C; end
u3(x::U3{C}) where {C} = Float64(x.c)
"""
const USER = "V" => """
export Disc
struct Disc; r::Float64; end
@implement Shape Disc begin; area(s) = 3.0 * s.r * s.r; end
"""
right("a trait, a container, twice, a union", [SHAPES, USER],
    "total(N(Sq(2.0))) == 5.0 && total(N(Disc(1.0))) == 4.0 && pick(P2{Int, Vector{Int}}([3, 4]), 2) == 4 && first_of(P2{String, Vector{String}}([\"a\"])) == \"a\" && both(Two(Sq(1.0), Sq(2.0))) == 5.0 && u3(U3(2)) == 2.0")
right("given a box", [SHAPES, USER], "total(N{Dynamic{Shape}}(Dynamic{Shape}(Disc(1.0)))) == 4.0")
const HEAD = """
export f, N, Shape
@trait Shape begin; area(s::Shape)::Float64; end
struct N{L <: Shape}; l::L; end
struct P2{T, A <: AbstractVector{T}}; a::A; end
"""
wrong("an operation the bound does not state", "W", r"perimeter|no method", ["W" => HEAD * "perimeter(x::Int) = 1.0\nf(x::N{L}) where {L} = perimeter(x.l)"])
wrong("a sum of elements of no stated type", "W", r"\+", ["W" => HEAD * "f(p::P2{T, A}, i::Int) where {T, A} = p.a[i] + p.a[i]"])
wrong("a field the trait does not declare", "W", r"radius", ["W" => HEAD * "f(x::N{L}) where {L} = x.l.radius"])
wrong("the same in a function it calls", "W", r"radius", ["W" => HEAD * "g(x) = x.radius\nf(x::N{L}) where {L} = g(x.l)"])
wrong("the same where the method writes the bound", "W", r"radius", ["W" => HEAD * "g(x) = x.radius\nf(x::N{L}) where {L <: Shape} = g(x.l)"])
done("n298_variable_within_the_structs_bound")
