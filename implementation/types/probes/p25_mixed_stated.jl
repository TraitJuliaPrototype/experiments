# P25: a signature that states mixed elements. How does the package's check read two elements of such a vector?
# Meters and Seconds are members of Additive with no + between them.
include("common.jl")
module Units
using TraitWorld
export Meters, Seconds
struct Meters; v::Float64; end
struct Seconds; v::Float64; end
for T in (:Meters, :Seconds)
    @eval begin
        Base.:+(a::$T, b::$T) = $T(a.v + b.v)
        Base.:-(a::$T, b::$T) = $T(a.v - b.v)
        Base.:-(a::$T) = $T(-a.v)
        Base.zero(::$T) = $T(0.0)
        Base.zero(::Type{$T}) = $T(0.0)
    end
end
@implement Additive Meters
@implement Additive Seconds
end
using .Units
one_by_one(label, ex) = mod(label, ex)
one_by_one("m1: Vector{Additive}, v[1] + v[2]", quote
module M1
using TraitWorld
@enforce_fully_typed @trait_module
export m1
function m1(v::Vector{Additive})::Additive; v[1] + v[2]; end
end
end)
one_by_one("m2: Vector{Dynamic{Additive}}, v[1] + v[2]", quote
module M2
using TraitWorld
@enforce_fully_typed @trait_module
export m2
function m2(v::Vector{Dynamic{Additive}})::Dynamic{Additive}; v[1] + v[2]; end
end
end)
one_by_one("m3: Vector{Union{Missing,T}}, v[1] + v[2]", quote
module M3
using TraitWorld
@enforce_fully_typed @trait_module
export m3
function m3(v::Vector{Union{Missing, T}})::Union{Missing, T} where {T <: Additive}; v[1] + v[2]; end
end
end)
one_by_one("m4: Vector{Union{Int,Float64}}, v[1] + v[2]", quote
module M4
using TraitWorld
@enforce_fully_typed @trait_module
export m4
function m4(v::Vector{Union{Int, Float64}})::Union{Int, Float64}; v[1] + v[2]; end
end
end)
one_by_one("m5: Vector{Union{Meters,Seconds}}, v[1] + v[2]", quote
module M5
using TraitWorld
using ..Units
@enforce_fully_typed @trait_module
export m5
function m5(v::Vector{Union{Meters, Seconds}})::Union{Meters, Seconds}; v[1] + v[2]; end
end
end)
one_by_one("m6: Vector{<:Additive}, v[1] + v[2]", quote
module M6
using TraitWorld
@enforce_fully_typed @trait_module
export m6
function m6(v::Vector{<:Additive})::Additive; v[1] + v[2]; end
end
end)
one_by_one("m7: Vector{T}, -v[1] (one value)", quote
module M7
using TraitWorld
@enforce_fully_typed @trait_module
export m7
function m7(v::Vector{T})::T where {T <: Additive}; -v[1]; end
end
end)
one_by_one("m8: Vector{Additive}, -v[1] (one value)", quote
module M8
using TraitWorld
@enforce_fully_typed @trait_module
export m8
function m8(v::Vector{Additive})::Additive; -v[1]; end
end
end)
one_by_one("m9: two arguments at the trait, a + b", quote
module M9
using TraitWorld
@enforce_fully_typed @trait_module
export m9
function m9(a::Additive, b::Additive)::Additive; a + b; end
end
end)
for M in (:M1, :M2, :M3, :M4, :M5, :M6, :M7, :M8, :M9)
    isdefined(Main, M) || continue
    println("-- ", M); verdicts(getfield(Main, M))
end
const MS = Union{Meters, Seconds}
isdefined(Main, :M5) && tr(() -> M5.m5(MS[Meters(1.0), Seconds(2.0)]), "m5(MS[Meters, Seconds])")
isdefined(Main, :M1) && tr(() -> M1.m1(Additive[Meters(1.0), Seconds(2.0)]), "m1(Additive[Meters, Seconds])")
isdefined(Main, :M9) && tr(() -> M9.m9(Meters(1.0), Seconds(2.0)), "m9(Meters, Seconds)")
isdefined(Main, :M7) && tr(() -> M7.m7(MS[Meters(1.0), Seconds(2.0)]), "m7(MS[Meters, Seconds])")
isdefined(Main, :M8) && tr(() -> M8.m8(Additive[Meters(1.0), Seconds(2.0)]), "m8(Additive[Meters, Seconds])")
