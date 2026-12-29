# Gate (stage ode, E-987, finding 781; traits §14.1): `f(x::N{L}) where {L}`, where `struct N{L <: Shape}` states `L`'s bound: `L` has that bound in the
# check. Code that asks more of `L` is refused as where the method writes the bound itself.
# (A struct with a field of a type that says too little is not exported: rule 8.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n298_variable_within_the_structs_bound.jl
include(joinpath(@__DIR__, "..", "ode", "programs.jl"))
const SHAPES = "S" => """
export Shape, area, Sq, N, total, first_of, pick, Two, both, U3, u3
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
    "total(N(Sq(2.0))) == 5.0 && total(N(Disc(1.0))) == 4.0 && pick(S.P2{Int, Vector{Int}}([3, 4]), 2) == 4 && first_of(S.P2{String, Vector{String}}([\"a\"])) == \"a\" && both(Two(Sq(1.0), Sq(2.0))) == 5.0 && u3(U3(2)) == 2.0")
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
export Rec, enter!, add!, val, wrapped
struct Wrap{T}; x::T; end
val(x::Float64) = x
val(x::Wrap) = 2.0
val(x)::Float64 = throw(ArgumentError("no number"))
wrapped(x) = val(x)
struct En{U,V}; other::Vector{Any}; own::Vector{U}; at::Vector{V}; end
struct Rec{U,V,C}; c::C; u::U; v::V; end
enter!(e::En{U,V}, r::Rec{U,V}) where {U,V} = (push!(e.own, r.u); push!(e.at, r.v); nothing)
enter!(e::En, r::Rec) = (push!(e.other, 1); nothing)
enter!(e::En, r)::Nothing = throw(ArgumentError("no record"))
add!(e::En, r) = enter!(e, r)
"""
right("a struct's family, and the variables another argument fixes", ["R" => ENTER, "V" => "export Own\nstruct Own; k::Int; end"],
    "(e = R.En{Own, Float64}(Any[], Own[], Float64[]); add!(e, Rec(1, Own(2), 0.5)); add!(e, Rec(1, 2, 0.5)); length(e.own) == 1 && length(e.other) == 1 && e.at == [0.5] && wrapped(1.5) == 1.5)")
wrong("a method that fixes no variable by the other argument", "R", r"convert", ["R" => ENTER * "export g\nbad!(e::En{U,V}, r::Rec) where {U,V} = (push!(e.own, r.u); nothing)\nbad!(e::En, r) = nothing\ng(e::En, r) = bad!(e, r)"])
wrong("the struct's own type asked for more than it states", "R", r"\+|length|no method", ["R" => ENTER * "export g\nsz(x::Wrap) = length(x.x)\nsz(x) = 0\ng(x) = sz(x)"])
wrong("one variable of two fixed", "R", r"convert", ["R" => ENTER * "export g\nbad!(e::En{U,V}, r::Rec{U}) where {U,V} = (push!(e.at, r.v); nothing)\nbad!(e::En, r) = nothing\ng(e::En, r) = bad!(e, r)"])
# Every method that may take an open value is read, also beside one whose part of the call the other argument fixes (`Rc{U}` in an `En{U}`), a
# part that Julia's inference does not record what it leaves out of.
const PARTS = """
export Sh, Tr, Rc, Sq, E1, h, seen
@trait Sh begin; ar(x::Sh)::Float64; end
@trait Tr{U} begin; at(x::Tr{U})::U; end
struct Sq; end
@implement Sh Sq begin; ar(x) = 1.0; end
struct Rc{U, C <: Sh}; u::U; c::C; end
struct E1{U}; u::U; end
struct R1; c::Any; end
three(x::Int) = x + 3
seen(e::E1, r) = h(e, r)
h(e::E1, r) = 0
"""
right("a method at a family the other argument fixes, one with the struct's bound unwritten", ["P" => PARTS * "h(e::E1{U}, r::Rc{U}) where {U} = 1\nh(e::E1, r::Rc) = 2\nh(e::E1, r::R1) = 3"],
    "seen(E1(1), Rc(1, Sq())) == 1 && seen(E1(1), Rc(1.0, Sq())) == 2 && seen(E1(1), P.R1(\"a\")) == 3 && seen(E1(1), 1) == 0")
wrong("a fault in a method beside one at a family the other argument fixes", "P", r"three", ["P" => PARTS * "h(e::E1{U}, r::Rc{U}) where {U} = 1\nh(e::E1, r::R1) = three(r.c)"])
wrong("the same beside one at a trait the other argument fixes", "P", r"three", ["P" => PARTS * "h(e::E1{U}, r::Tr{U}) where {U} = 1\nh(e::E1, r::R1) = three(r.c)"])
wrong("the struct's bound asked for more", "P", r"radius", ["P" => PARTS * "h(e::E1{U}, r::Rc{U,C}) where {U,C} = r.c.radius"])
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
wrong("the tuple's elements asked for a sum", "T", r"getindex", ["T" => ALL * "export g\nsm(x::Tuple) = x[1] + x[1]\nsm(x) = 0\ng(x) = sm(x)"])
wrong("the elements given to a function that takes numbers", "T", r"getindex", ["T" => ALL * "export g\nfl(x::Float64) = x\nsm(x::NTuple{N,T}) where {N,T} = fl(x[1])\nsm(x) = 0.0\ng(x) = sm(x)"])
# A field read by its name in a function that takes a tuple, or any number of arguments: the field's own type.
const PART = """
export Part, amount, first_amount
struct Part; label::String; n::Int; end
three(x::Int) = x + 3
amount(ps::Part...) = (s = 0; for p in ps; s += three(p.n); end; s)
of(p::Part) = three(p.n)
first_amount(ps::Tuple, p::Part) = of(p)
"""
right("a field beside a tuple", ["Q" => PART], "amount(Part(\"a\", 1), Part(\"b\", 2)) == 9 && first_amount((1, 2), Part(\"a\", 1)) == 4")
wrong("another field there", "Q", r"three", ["Q" => PART * "export g\ng(ps::Part...) = three(ps[1].label)"])
wrong("a field whose name the count decides", "Q", r"three", ["Q" => PART * "export g\ng(p::Part, xs::Tuple) = three(getproperty(p, length(xs) == 1 ? :n : :label))"])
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
# An own call at an argument whose type says too little (`Any`, a field's) is left to dispatch, beside an open value as alone.
const LEFT = "export f\nstruct R; x::Any; end\n"
wrong("an own call left to dispatch beside an open value", "P", r"left to dispatch", ["P" => LEFT * "g(v, x) = 1\ng(v, x::Int) = x\ng(v, x::String) = 2\nf(v::Vector{T}, r::R) where {T} = g(v, r.x)"])
wrong("the same alone", "P", r"left to dispatch", ["P" => LEFT * "g(x) = 1\ng(x::Int) = x\ng(x::String) = 2\nf(r::R) = g(r.x)"])
right("one method that takes it", ["P" => LEFT * "g(v, x) = 1\nf(v::Vector{T}, r::R) where {T} = g(v, r.x)"], "f([1], P.R(2)) == 1")
# An own call given a value known by its trait, to a function or a constructor: read at the box where the method takes the trait.
const GIVEN = """
export e, Rec
struct Cb; f::Any; g::Any; end
struct Rec{T,C <: Callable{Tuple{T},Bool},D <: Callable{Tuple{T},Int}}; c::C; d::D; end
Rec{T}(c::Callable{Tuple{T},Bool}, d::Callable{Tuple{T},Int}) where {T} = Rec{T,typeof(c),typeof(d)}(c, d)
s(c::Callable{Tuple{String},Bool}) = c("a")
h(c::Callable{Tuple{Int},Bool}) = c(1)
"""
right("given to a function", ["P" => GIVEN * "e(cb::Cb) = h(cb.f::Callable{Tuple{Int},Bool})"], "e(P.Cb((x::Int) -> x > 0, 0))")
right("given to a constructor", ["P" => GIVEN * "e(cb::Cb) = (r = Rec{Int}(cb.f::Callable{Tuple{Int},Bool}, cb.g::Callable{Tuple{Int},Int}); r.c(1) ? r.d(1) : 0)"],
      "e(P.Cb((x::Int) -> x > 0, (x::Int) -> x + 1)) == 2")
# (each taken as dynamic: at a variable a build does not split the constructor over the functions the program knows for both)
right("given to a constructor at a variable", ["P" => GIVEN * "e(cb::Cb, v::Vector{T}) where {T} = Rec{T}(default_dynamic(Callable{Tuple{T},Bool}, cb.f::Callable{Tuple{T},Bool}), default_dynamic(Callable{Tuple{T},Int}, cb.g::Callable{Tuple{T},Int})).d(v[1])"],
      "e(P.Cb((x::Int) -> x > 0, (x::Int) -> x + 1), [4]) == 5")
wrong("a function's method for another signature", "P", r"no method", ["P" => GIVEN * "e(cb::Cb) = s(cb.f::Callable{Tuple{Int},Bool})"])
wrong("a constructor's", "P", r"no method", ["P" => GIVEN * "e(cb::Cb) = Rec{String}(cb.f::Callable{Tuple{Int},Bool}, cb.g::Callable{Tuple{Int},Int})"])
wrong("a function's, at a variable", "P", r"no method", ["P" => GIVEN * "e(cb::Cb, v::Vector{T}) where {T} = s(cb.f::Callable{Tuple{T},Bool})"])
wrong("the field of what was made, called at another type", "P", r"outside its Callable", ["P" => GIVEN * "e(cb::Cb) = Rec{Int}(cb.f::Callable{Tuple{Int},Bool}, cb.g::Callable{Tuple{Int},Int}).c(\"a\")"])
# A type as an argument, a family too, is one value; a family of arrays is read at a fresh element type under its bound.
const FAM = "export f\nstruct W; v::Any; end\n"
right("a family's type given", ["P" => FAM * "mk(::Type{Vector}, x) = 1\nf(x) = mk(Vector, x)"], "f(2) == 1")
wrong("another family's type", "P", r"no method", ["P" => FAM * "mk(::Type{Vector}, x) = 1\nf(x) = mk(Matrix, x)"])
right("a family of arrays given", ["P" => FAM * "n(x, v::Vector) = length(v)\nf(x, w::W) = n(x, w.v::Vector{T} where {T <: Real})"], "f(1, P.W([1, 2])) == 2")
wrong("a method that takes a part of the family", "P", r"part|left to dispatch|no method", ["P" => FAM * "n(x, v::Vector{Int}) = 1\nf(x, w::W) = n(x, w.v::Vector{T} where {T <: Real})"])
wrong("its element asked for more", "P", r"three", ["P" => FAM * "three(x::Int) = 3\nn(x, v::Vector) = three(v[1])\nf(x, w::W) = n(x, w.v::Vector{T} where {T <: Real})"])
# An exception keeps the function it names and never calls it
const NAMES = """
export e, A, M, N
@trait A begin; a(x::A)::Int; end
struct M; end
struct N; end
a(::M) = 1
@implement A M
g(x::A) = a(x)
"""
right("an exception that names a function", ["P" => NAMES * "e(x) = x isa A ? g(x) : throw(MethodError(g, (x,)))"], "e(M()) == 1")
wrong("the function read there and called", "P", r"left to dispatch|undeclared", ["P" => NAMES * "e(x) = MethodError(g, (x,)).f(x)"])
wrong("an exception of the module's own that calls it", "P", r"no method", ["P" => NAMES * "struct Er{F} <: Exception; f::F; Er(f::F, x) where {F} = (f(x); new{F}(f)); end\ne(x) = Er(g, x)"])
# A family bounded by a family: each open type at its bound; a struct bounded by an intersection of traits, one with an open parameter
const NEST = "export e\n"
right("a vector of vectors", ["P" => NEST * "n(u::Vector{<:Integer}) = length(u)\ne(u::Vector{<:Vector{<:Integer}}) = length(u) == 0 ? 0 : n(u[1])"], "e([[1, 2]]) == 2")
wrong("its inner element taken for one type", "P", r"th|no method|part", ["P" => NEST * "th(x::Int) = 3\ne(u::Vector{<:Vector{<:Integer}}) = th(u[1][1])"])
wrong("an inner vector taken for a number", "P", r"\+", ["P" => NEST * "e(u::Vector{<:Vector{<:Integer}}) = u[1] + 1"])
const TWO = """
export e, V, A, B2, M
@trait A{U} begin; a(x::A{U})::U; end
@trait B2 begin; b(x::B2)::Int; end
struct V{S <: All{A,B2}}; s::S; end
struct M{U}; u::U; end
a(m::M) = m.u
b(::M) = 1
@implement A{U} M{U} where {U}
@implement B2 M{U} where {U}
"""
right("a struct bounded by an intersection with an open parameter", ["P" => TWO * "e(v::V) = b(v.s)"], "e(V(M(2.0))) == 1")
wrong("its value asked for more", "P", r"length|no method", ["P" => TWO * "e(v::V) = length(v.s)"])
wrong("two of them added", "P", r"\+|no method", ["P" => TWO * "e(v::V, w::V) = v.s + w.s"])
done("n298_variable_within_the_structs_bound")
