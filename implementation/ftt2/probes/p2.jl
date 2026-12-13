# FT-T2 probe P2 (after the Opus review): ambiguities in Base among the functions the numeric traits' methods touch;
# a stand-in under an intersection; FloatLike's defaults at Base's members unchanged
using Test, TraitWorld
fs = (max, min, clamp, abs2, ^, <, <=, abs, sqrt, oftype, zero, one, +, -, *, /, ==, isequal, isless, hash, typemax, typemin, eps, isnan)
amb = [a for a in Test.detect_ambiguities(Base; recursive = true) if a[1].name in map(nameof, fs)]
println("ambiguities among the numeric functions: ", length(amb))
foreach(a -> println("  ", a[1], "\n  ", a[2]), first(amb, 10))
S = TraitWorld.opaque_under(All{IntegerLike, Bounded}, 7)
println("stand-in under an intersection: ", S, "; <: IntegerLike ", S <: IntegerLike, ", <: Bounded ", S <: Bounded, ", <: Equatable ", S <: Base.Equatable)
@show 2.0^-9 Float16(2)^3 big"2.0"^2 max(NaN, 1.0) min(1.0f0, 2.0f0) clamp(5, 1, 3) clamp(2.5, 0.0, 1.0) abs2(-3.0)
@show which(max, (Float64, Float64)).module which(abs2, (Float32,)).module which(^, (Float64, Int)).module
