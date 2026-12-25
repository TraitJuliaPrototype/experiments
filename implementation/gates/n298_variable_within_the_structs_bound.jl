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
# Splitting an open value over a function's methods: at a struct's family (`Rec{U,V}`) the arm has the struct's own types, open under their
# bounds; the variables that the call's other arguments fix are the same types in the arm.
const ENTER = """
export En, Rec, enter!, add!, val, wrapped
struct Wrap{T}; x::T; end
val(x::Float64) = x
val(x::Wrap) = 2.0
val(x) = throw(ArgumentError("no number"))
wrapped(x) = val(x)
struct En{U,V}; other::Vector{Any}; own::Vector{U}; at::Vector{V}; end
struct Rec{U,V,C}; c::C; u::U; v::V; end
enter!(e::En{U,V}, r::Rec{U,V}) where {U,V} = (push!(e.own, r.u); push!(e.at, r.v); nothing)
enter!(e::En, r::Rec) = (push!(e.other, 1); nothing)
enter!(e::En, r) = throw(ArgumentError("no record"))
add!(e::En, r) = enter!(e, r)
"""
right("a struct's family, and the variables another argument fixes", ["R" => ENTER, "V" => "export Own\nstruct Own; k::Int; end"],
    "(e = En{Own, Float64}(Any[], Own[], Float64[]); add!(e, Rec(1, Own(2), 0.5)); add!(e, Rec(1, 2, 0.5)); length(e.own) == 1 && length(e.other) == 1 && e.at == [0.5] && wrapped(1.5) == 1.5)")
wrong("a method that fixes no variable by the other argument", "R", r"convert", ["R" => ENTER * "export g\nbad!(e::En{U,V}, r::Rec) where {U,V} = (push!(e.own, r.u); nothing)\nbad!(e::En, r) = nothing\ng(e::En, r) = bad!(e, r)"])
wrong("the struct's own type asked for more than it states", "R", r"\+|length|no method", ["R" => ENTER * "export g\nsz(x::Wrap) = length(x.x)\nsz(x) = 0\ng(x) = sz(x)"])
wrong("one variable of two fixed", "R", r"convert", ["R" => ENTER * "export g\nbad!(e::En{U,V}, r::Rec{U}) where {U,V} = (push!(e.at, r.v); nothing)\nbad!(e::En, r) = nothing\ng(e::En, r) = bad!(e, r)"])
# A value of open type that may be a tuple: a method for `Tuple` or `NTuple{N,T}` is read at one element, as an entry's own tuple argument is.
const ALL = """
export Bag, all!, keep!
struct Bag; xs::Vector{Int}; end
all!(b::Bag, xs::Tuple) = (for x in xs; one!(b, x); end; nothing)
all!(b::Bag, xs::Vector) = (for x in xs; one!(b, x); end; nothing)
all!(b::Bag, x) = one!(b, x)
one!(b::Bag, x::Int) = (push!(b.xs, x); nothing)
one!(b::Bag, x) = throw(ArgumentError("no number"))
keep!(b::Bag, x) = all!(b, x)
"""
right("a value that may be a tuple", ["T" => ALL], "(b = Bag(Int[]); keep!(b, (1, 2)); keep!(b, 3); keep!(b, [4]); keep!(b, ()); b.xs == [1, 2, 3, 4])")
wrong("the tuple's elements asked for a sum", "T", r"\+", ["T" => ALL * "export g\nsm(x::Tuple) = x[1] + x[1]\nsm(x) = 0\ng(x) = sm(x)"])
wrong("the elements given to a function that takes numbers", "T", r"fl|no method", ["T" => ALL * "export g\nfl(x::Float64) = x\nsm(x::NTuple{N,T}) where {N,T} = fl(x[1])\nsm(x) = 0.0\ng(x) = sm(x)"])
# A family written bare (`x::Holder`), its variable bounded by a trait with an operation on two of the same type: read as `Holder{T} where T` is.
const HOLD = """
export Num, Holder, twice, sum2
@trait Num begin; Base.:+(a::Self, b::Self)::Self; end
@implement Num Float64
@implement Num Int
struct Holder{T <: Num}; x::T; y::T; end
sum2(h::Holder{T}) where {T} = h.x + h.y
twice(h::Holder) = sum2(h) + h.x
"""
right("a family written bare", ["H" => HOLD], "twice(Holder(1.0, 2.0)) == 4.0 && twice(Holder(1, 2)) == 4")
wrong("a family written bare, its number asked for more", "H", r"\*", ["H" => HOLD * "export g\ng(h::Holder) = h.x * h.y"])
wrong("the numbers of two families added", "H", r"\+", ["H" => HOLD * "export g\ng(h::Holder, k::Holder) = h.x + k.x"])
# `f::Callable`, a function kept before its signature is known: it is a `Callable` wherever one is asked for, and no call of it is known.
const KEEP = """
export Event, fired, two
noinit(x) = nothing
struct Event; c::Callable; a::Callable; Event(c::Callable, a::Union{Nothing,Callable}; init::Callable = noinit) = new(c, told(a)); end
told(a::Callable) = a
told(::Nothing) = throw(ArgumentError("no function"))
fired(e::Event, x::Int)::Int = (f = e.c::Callable{Tuple{Int},Int}; f(x))
"""
right("a function kept", ["K" => KEEP], "fired(Event(x -> x + 1, x -> nothing), 2) == 3")
wrong("a call of it", "K", r"f|call|method", ["K" => KEEP * "export g\ng(f::Callable) = f(1)"])
wrong("a call of it without arguments", "K", r"f|call|method", ["K" => KEEP * "export g\ng(f::Callable) = f()"])
wrong("given where a signature is asked for", "K", r"at|method", ["K" => KEEP * "export g\nat(f::Callable{Tuple{Int},Int}) = f(1)\ng(f::Callable) = at(f)"])
done("n298_variable_within_the_structs_bound")
