# Question 3: the order of a membership and the code that calls the operation. A method that claims an `Int` and gives a String joins after the code has run; asked: the code that ran, and the same source compiled afterwards (`c_`).
using TraitWorld
module M
using TraitWorld
@trait_module
@trait Grow begin; gsz(x::Grow)::Int; end
struct R1; x::Any; end; gsz(r::R1) = r.x; @implement Grow R1
gsz(x::Int32) = Base.inferencebarrier("a"); gsz(x::Int16) = 1; gsz(x::Int8) = 2; gsz(x::Float32) = 3
abstract type Ab end; struct A1 <: Ab; x::Any; end; struct A2 <: Ab; x::Any; end; gsz(a::A1) = a.x; gsz(a::A2) = a.x
struct Bx{T}; x::T; end; gsz(b::Bx) = Base.inferencebarrier("b")
struct Cn{T}; x::Vector{T}; end
end
const SRC = [
 "a field typed Real"            => "(h::Base.RefValue{Real}) -> gsz(h[])"          => () -> Ref{Real}(Int32(1)),
 "an argument, specialized"      => "(x::Real) -> gsz(x)"                            => () -> Int32(1),
 "an argument, @nospecialize"    => "(@nospecialize(x::Real)) -> gsz(x)"             => () -> Int32(1),
 "a small union"                 => "(v::Vector{Union{Int32,Int16}}) -> gsz(v[1])"   => () -> Union{Int32,Int16}[Int32(1)],
 "an abstract element, two subtypes" => "(v::Vector{Ab}) -> gsz(v[1])"               => () -> M.Ab[M.A1("a")],
 "a family's member, Bx"         => "(v::Vector{Bx}) -> gsz(v[1])"                   => () -> M.Bx[M.Bx(1)],
 "an element typed Any"          => "(v::Vector{Any}) -> gsz(v[1])"                  => () -> Any[Int32(1)],
]
ans(f, a) = try; "goes on with $(repr(Base.invokelatest(f, a)))" catch e; "raises " * string(nameof(typeof(e))) * (occursin("declared result", sprint(showerror, e)) ? " (named)" : "") end
for (k, (n, (s, _))) in enumerate(SRC); Core.eval(M, Meta.parse("f$k = $(s)")); Core.eval(M, Meta.parse("c_$k = $(s)")); end
args = [Base.invokelatest(a) for (_, (_, a)) in SRC]
before = [ans(getglobal(M, Symbol(:f, k)), args[k]) for k in eachindex(SRC)]
Core.eval(M, :(@implement Grow Int32; @implement Grow A1; @implement Grow Bx{Int}))
for (k, (n, (s, _))) in enumerate(SRC)
    println(rpad(n, 36), "before: ", rpad(before[k], 20), " the code that ran: ", rpad(ans(getglobal(M, Symbol(:f, k)), args[k]), 28), " compiled now: ", ans(getglobal(M, Symbol(:c_, k)), args[k]))
end
