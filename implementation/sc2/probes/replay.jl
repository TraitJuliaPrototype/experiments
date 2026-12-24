# replay.jl : more definitions whose text the session does not have, or that only the types reach
include("base-try.jl")
macro two(name, T)
    esc(:(mutable struct $name{A<:$T} <: AbstractString; const a::Vector{A}; b::Union{Missing,Int}; end))
end
try_("params", ["using TraitWorld", "@two Pair2 Real", "size2(p::Pair2) = length(p.a)", "main(args::Vector{String}) = (print(size2(Pair2{Int}([1, 2], 3))); 0)"])
macro withcons(name)
    esc(:(struct $name; a::Int; $name(a::Int) = new(a + 1); end))
end
try_("ownconstructor", ["@withcons Cons", "main(args::Vector{String}) = (print(Cons(1).a); 0)"])
try_("again", ["@eval struct Twice; a::Int; end", "g(t::Twice) = t.a", "@eval struct Twice; a::Int; b::Int; end", "h(t::Twice) = t.a + t.b", "main(args::Vector{String}) = (print(h(Twice(1, 2))); 0)"])
try_("member", ["using TraitWorld", "@trait Area1 begin\n area1(s::Area1)::Float64\nend", "struct Sq1\n a::Float64\nend", "@implement Area1 Sq1 begin\n area1(s) = s.a^2\nend",
    "struct Ci1\n a::Float64\nend", "@implement Area1 Ci1 begin\n area1(s) = s.a\nend", "main(args::Vector{String}) = (print(area1(Sq1(2.0))); 0)"])
try_("functor", ["struct Poly1\n a::Float64\nend", "(p::Poly1)(x::Float64) = p.a * x", "main(args::Vector{String}) = (print(Poly1(2.0)(3.0)); 0)"])
try_("kwdef", ["Base.@kwdef struct Opt1\n a::Int = 3\n b::Float64 = 2.0\nend", "main(args::Vector{String}) = (print(Opt1(; b = 1.0).a); 0)"])
