# joins.jl: the results of the repaired joins on every pair of a set of types, to be compared between builds.   ARGS[1]: the file written
base = Any[Int, Float64, Bool, String, Nothing, Missing, Any, Union{}, Real, Number, AbstractVector, Vector, Vector{Int}, Vector{Float64}, Vector{<:Real}, Matrix{Int}, Array{Int}, AbstractArray{Int}, Dict{Int,Int}, Dict{Symbol,Any},
    Type, Type{Int}, Type{Float64}, Type{<:Real}, Union{Int,Nothing}, Union{Int,Float64}, Union{Missing,Vector{Int}}, Pair{Int,Float64}, Pair{Int}, Pair, Ref{Int}, Base.RefValue{Int}, Val{1}, Val{2}, NTuple, UnitRange{Int}, StepRange{Int,Int}]
els = Any[Int, Float64, Nothing, Any, Union{}, Real, Union{Int,Missing}, Vector{Int}, Vector, Vector{<:Real}]
tups = Any[Tuple{}, Tuple, NTuple{3,Int}, NTuple{2,Any}, Tuple{Vararg{Int}}, Tuple{Int,Vararg{Real}}, Tuple{Vararg{T,2}} where T, Tuple{T,T} where T, Tuple{T,Vararg{T}} where T<:Real]
for a in els; a === Union{} && continue; push!(tups, Tuple{a}, Tuple{a,Vararg{a}}, Tuple{Vararg{a}}, Tuple{Int,String,a}); for b in els; b === Union{} && continue; push!(tups, Tuple{a,b}, Tuple{a,Vararg{b}}); end; end
nts = Any[@NamedTuple{a::Int}, @NamedTuple{a::Float64}, @NamedTuple{a::Int, b::Float64}, @NamedTuple{a::Real, b::Any}, NamedTuple{(:a,)}, NamedTuple]
all = vcat(base, unique(tups), nts, Any[Vector{t} for t in tups[1:20]], Any[Pair{t,Int} for t in tups[1:20]]); s(f, x...) = try; string(f(x...)); catch e; "throws " * string(typeof(e)); end
n = 0; open(ARGS[1], "w") do io
    for a in all, b in all; println(io, s(typejoin, a, b), "\t", s(Base.promote_typejoin, a, b), "\t", a in base && b in base ? s(promote_type, a, b) : ""); global n += 1; end
    for a in all; println(io, s(Base.promote_typejoin_union, a), "\t", a isa DataType && a <: Tuple ? s(Base.typejoin_union_tuple, a) * "\t" * s(eltype, a) : ""); end
end; println(length(all), " types, ", n, " pairs")
