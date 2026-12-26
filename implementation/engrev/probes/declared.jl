# repair 2: does the surface refuse a checked package's method of a *declared* function of Base with another result?
include("lib.jl")
for (i, d) in enumerate(["Base.:(==)(a::Cond, b::Cond)::Cond = a", "Base.isless(a::Cond, b::Cond)::Cond = a", "Base.length(a::Cond)::Cond = a", "Base.isempty(a::Vector{Cond})::Cond = a[1]", "Base.in(a::Cond, v::Vector{Cond})::Cond = a", "Base.any(f::Function, v::Vector{Cond})::Cond = v[1]", "Base.allunique(v::Vector{Cond})::Cond = v[1]", "Base.hash(a::Cond, h::UInt)::Cond = a"])
    println("-- ", d); mod("B$i", "struct Cond\n    text::String\nend\n$d"; n = 330)
end
fs = [nameof(f) for f in Base.invokelatest(TW._declared_functions)]
println("declared functions: ", length(fs), "\n", join(fs, " "))
