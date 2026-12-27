module Pk
using TraitWorld
@trait Uniform{T} begin
    @enforce_concrete_only T
    T = eltype(Self)
    at(c::Uniform{T}, i::Int)::T
end
at(v::Vector{T}, i::Int) where {T} = v[i]
@implement Uniform{T} Vector{T} where {T}
pick(a::T, b::T) where {T} = a
firsttwo(v::Uniform{T}) where {T} = pick(at(v, 1), at(v, 2))
@enforce_concrete_only T plain(v::Vector{T}) where {T} = pick(v[1], v[2])
end
using TraitWorld
show1(name, f) = (r = try repr(f()) catch e; "RAISES " * first(sprint(showerror, e), 420) end; println(rpad(name, 34), " => ", replace(r, "\n" => " | ")))
U = Union{Int,Float64}
for (n, v) in (("Vector{Float64}", [1.0, 2.0]), ("Vector{Union{Int,Float64}}", U[1, 2.0]), ("Vector{Union{Missing,Float64}}", Union{Missing,Float64}[missing, 2.0]), ("Vector{Any}", Any[1, 2.0]), ("Vector{Real}", Real[1, 2.0]))
    show1("trait  " * n, () -> Pk.firsttwo(v))
    show1("method " * n, () -> Pk.plain(v))
    println("   a member by <: ", typeof(v) <: Pk.Uniform)
end
