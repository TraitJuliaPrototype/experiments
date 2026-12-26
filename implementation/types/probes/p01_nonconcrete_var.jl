# P01: a type variable bound to a type no value has. The package check reads each variable at one opaque concrete type.
# Julia binds a variable in an invariant place (Vector{T}, Type{T}, a struct's parameter, a trait's parameter) to any
# type: a union, a trait, Union{}.
include("common.jl")
mod("P01 the package", quote
module Gen
using TraitWorld
@enforce_fully_typed @trait_module
export add2, zero_of, sum0, Pair2, tot, itsum
function add2(v::Vector{T})::T where {T <: Arithmetic}; v[1] + v[2]; end
function zero_of(::Type{T})::T where {T <: Additive}; zero(T); end
function sum0(v::Vector{T})::T where {T <: Additive}
    s = zero(T)
    for x in v; s = s + x; end
    return s
end
struct Pair2{F <: Additive}; a::F; b::F; end
function tot(p::Pair2{F})::F where {F <: Additive}; p.a + p.b; end
function itsum(xs::Iterable{T})::T where {T <: Additive}
    s = zero(T)
    for x in xs; s = s + x; end
    return s
end
end
end)
using .Gen
verdicts(Gen)
const U = Union{Int, Float64}
println("--- the bound as a subset test")
tr(() -> U <: Arithmetic, "Union{Int,Float64} <: Arithmetic")
tr(() -> Arithmetic <: Arithmetic, "Arithmetic <: Arithmetic")
tr(() -> Union{} <: Arithmetic, "Union{} <: Arithmetic")
tr(() -> Union{Int, Missing} <: Arithmetic, "Union{Int,Missing} <: Arithmetic")
tr(() -> Dynamic{Arithmetic} <: Arithmetic, "Dynamic{Arithmetic} <: Arithmetic")
println("--- calls in a session")
tr(() -> add2([1, 2]), "add2(Vector{Int})")
tr(() -> add2(U[1, 2.0]), "add2(Vector{Union{Int,Float64}})")
tr(() -> add2(U[1, 2]), "add2(Vector{Union}) two Ints")
tr(() -> add2(Arithmetic[1, 2.0]), "add2(Vector{Arithmetic})")
tr(() -> add2(Arithmetic[1, 2//1]), "add2(Vector{Arithmetic}) Int, Rational")
tr(() -> add2(Union{Int8, Int}[Int8(1), 2]), "add2(Vector{Union{Int8,Int}})")
tr(() -> zero_of(Int), "zero_of(Int)")
tr(() -> zero_of(U), "zero_of(Union{Int,Float64})")
tr(() -> zero_of(Additive), "zero_of(Additive)")
tr(() -> zero_of(Union{}), "zero_of(Union{})")
tr(() -> sum0(U[]), "sum0(empty Vector{Union})")
tr(() -> sum0(U[1, 2.0]), "sum0(Vector{Union})")
tr(() -> sum0(Union{}[]), "sum0(Vector{Union{}})")
tr(() -> tot(Pair2(1, 2)), "tot(Pair2{Int})")
tr(() -> tot(Pair2{U}(1, 2.0)), "tot(Pair2{Union})")
tr(() -> tot(Pair2{Additive}(1, 2.0)), "tot(Pair2{Additive})")
tr(() -> itsum(U[1, 2.0]), "itsum(Vector{Union})")
tr(() -> itsum(U[]), "itsum(empty Vector{Union})")
println("--- the build's own check at these types (fully_typed)")
for (f, a) in ((add2, (Vector{Int},)), (add2, (Vector{U},)), (add2, (Vector{Arithmetic},)), (zero_of, (Type{U},)),
               (sum0, (Vector{U},)), (tot, (Pair2{U},)), (itsum, (Vector{U},)))
    tr(string("fully_typed(", f, ", ", a, ")")) do
        r = fully_typed(f, a)
        (isfullytyped(r), isfullytyped(r; session = true))
    end
end
# a program that is fully typed and calls the package at a union
prog(v::Vector{U}) = add2(v)
tr(() -> (r = fully_typed(prog, (Vector{U},)); show(stdout, MIME"text/plain"(), r); isfullytyped(r)), "fully_typed(prog)")
