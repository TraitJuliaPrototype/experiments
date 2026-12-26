# P24: the parts of a contract that speak of the type itself, at a union: zero(::Type{Self}), one, and an associated
# type stated by an equation (Iterable's T = eltype(Self)). And whether the results of + stay inside the union.
include("common.jl")
println("--- zero and one of a union: Base's fallback convert(T, 0)")
for V in (Union{Int, Float64}, Union{Float32, Float64}, Union{Int8, Int16}, Union{Int8, Float64}, Union{Int, UInt8}, Union{Bool, Int}, Union{Int, BigInt})
    tr(() -> zero(V), "zero($V)"); tr(() -> one(V), "one($V)")
end
println("--- + of two parts: is the result one of the union's")
for (A, B) in ((Int, Float64), (Int8, Int16), (Int8, UInt8), (Bool, Int), (Int, BigInt), (BigInt, Float64), (Int, Rational{Int}), (Rational{Int}, Float64), (Float64, Complex{Int}), (Float16, Int))
    V = Union{A, B}; vals = Any[A(1), B(1)]
    rs = Any[typeof(x + y) for x in vals for y in vals]
    println(rpad(string(V), 44), " + gives ", join(unique(rs), ", "), ";  all inside: ", all(r -> r <: V, rs), ";  parts <: Arithmetic: ", V <: Arithmetic)
end
tr(() -> (Bool <: Additive, typeof(true + true)), "Bool <: Additive, typeof(true + true)")
println("--- an associated type at a union of members")
const VU = Union{Vector{Int}, Vector{Float64}}
tr(() -> (VU <: Iterable, VU <: Iterable{Int}, VU <: Iterable{<:Real}, VU <: Iterable{Union{Int, Float64}}, VU <: Iterable{Any}), "VU <: Iterable, {Int}, {<:Real}, {Union}, {Any}")
tr(() -> eltype(VU), "eltype(VU)")
el(v::Vector{C}) where {T, C <: Iterable{T}} = T
el2(v::Vector{C}) where {C <: Iterable} = eltype(C)
el3(x::C) where {T, C <: Iterable{T}} = T
tr(() -> el(Vector{Int}[[1]]), "el(Vector{Vector{Int}})")
tr(() -> (Vector{VU} <: (Vector{C} where {T, C <: Iterable{T}})), "Vector{VU} <: Vector{C} where {T, C<:Iterable{T}}")
tr(() -> el(VU[[1], [2.0]]), "el(Vector{VU})")
tr(() -> el2(VU[[1], [2.0]]), "el2(Vector{VU})")
tr(() -> (el3([1]), el3([2.0])), "el3 at each part")
const SU = Union{Vector{Int}, UnitRange{Int}}
tr(() -> (SU <: Iterable{Int}, eltype(SU)), "SU = Union{Vector{Int},UnitRange{Int}}: <: Iterable{Int}, eltype")
tr(() -> el(SU[[1], 1:2]), "el(Vector{SU})")
tr(() -> el2(SU[[1], 1:2]), "el2(Vector{SU})")
mod("G4: a package that uses the equation", quote
module G4
using TraitWorld
@enforce_fully_typed @trait_module
export elt, firsts
function elt(v::Vector{C})::Type{T} where {T, C <: Iterable{T}}; eltype(C); end
function firsts(v::Vector{C})::Vector{T} where {T, C <: Iterable{T}}; w = T[]; for c in v; for x in c; push!(w, x); break; end; end; w; end
end
end)
if isdefined(Main, :G4)
    verdicts(G4)
    tr(() -> G4.elt(Vector{Int}[[1]]), "elt(Vector{Vector{Int}})")
    tr(() -> G4.elt(VU[[1], [2.0]]), "elt(Vector{VU})")
    tr(() -> G4.firsts(VU[[1], [2.0]]), "firsts(Vector{VU})")
    tr(() -> G4.elt(SU[[1], 1:2]), "elt(Vector{SU})")
    tr(() -> G4.firsts(SU[[1], 1:2]), "firsts(Vector{SU})")
    tr(() -> TW.fully_typed(G4.elt, (Vector{VU},)), "fully_typed(elt, (Vector{VU},))")
    tr(() -> TW.fully_typed(G4.elt, (Vector{SU},)), "fully_typed(elt, (Vector{SU},))")
    tr(() -> TW.fully_typed(G4.firsts, (Vector{SU},)), "fully_typed(firsts, (Vector{SU},))")
end
