# The function barrier into a function whose argument is bounded by a trait, against the same program without traits (on the same build).
# julia --project=<TraitWorld> traits.jl <out>
include("timer.jl")
using TraitWorld
@trait Law begin
    force(l::Law, x::Float64)::Float64
end
@trait ErasedLaw begin
    @default_dynamic
    pull(l::ErasedLaw, x::Float64)::Float64
end
struct Spring; k::Float64; end; struct Well; g::Float64; end
force(s::Spring, x::Float64)::Float64 = -s.k * x; force(w::Well, x::Float64)::Float64 = -w.g
pull(s::Spring, x::Float64)::Float64 = -s.k * x; pull(w::Well, x::Float64)::Float64 = -w.g
@implement Law Spring; @implement Law Well; @implement ErasedLaw Spring; @implement ErasedLaw Well
plain_force(s::Spring, x) = -s.k * x; plain_force(w::Well, x) = -w.g
plain_loop(l, x) = (s = 0.0; for a in x; s += plain_force(l, a); end; s)
function law_loop(l::Law, x::Vector{Float64})::Float64; s = 0.0; for a in x; s += force(l, a); end; return s; end
function erased_loop(l::ErasedLaw, x::Vector{Float64})::Float64; s = 0.0; for a in x; s += pull(l, a); end; return s; end
plain_apply(f::F, x) where {F} = (s = 0.0; for a in x; s += f(a); end; s)
function callable_apply(f::Callable{Tuple{Float64},Float64}, x::Vector{Float64})::Float64; s = 0.0; for a in x; s += f(a); end; return s; end
plain_total(x) = (s = 0.0; for a in x; s += a; end; s)
function iter_total(x::Iterable{Float64})::Float64; s = 0.0; for a in x; s += a; end; return s; end
struct Loose; law; data::Vector{Float64}; f; end
const L = Loose(Spring(2.0), v(1000), x -> 0.5x)
for n in (10, 1000)
    l = Loose(L.law, v(n), L.f)
    say("a law of unknown type, loop of $n: no trait", l -> plain_loop(l.law, l.data), l)
    say("  the function takes l::Law", l -> law_loop(l.law, l.data), l)
    say("  l::ErasedLaw, a trait that erases by default", l -> erased_loop(l.law, l.data), l)
    say("  the same, called with compiled_for(l)", l -> erased_loop(compiled_for(l.law), l.data), l)
    say("a function of unknown type, loop of $n: f::F", l -> plain_apply(l.f, l.data), l)
    say("  f::Callable{Tuple{Float64},Float64}", l -> callable_apply(l.f, l.data), l)
    say("  the same, called with compiled_for(f)", l -> callable_apply(compiled_for(l.f), l.data), l)
    say("a container of unknown type, loop of $n: no trait", l -> plain_total(l.law), Loose(v(n), v(1), 1))
    say("  the function takes x::Iterable{Float64}", l -> iter_total(l.law), Loose(v(n), v(1), 1))
end
close(OUT)
