using TraitWorld
f(v::Vector{T}) where {T<:TraitWorld.Arithmetic} = v[1] + v[2]
g(a::T, b::T) where {T<:TraitWorld.Arithmetic} = a + b
@show Union{Int,Float64} <: TraitWorld.Arithmetic
@show Union{Int,String} <: TraitWorld.Arithmetic
@show f(Union{Int,Float64}[1, 2.5])
@show try g(1, 2.5) catch e; typeof(e) end
@show Union{Int,String} <: Base.Equatable
