# m510, finding 525: a family whose bound is a union, as the library declares it.      union.jl
using TraitWorld; @trait Q; @implement Q Vector{T} where {T<:Union{AbstractFloat,Int}}
println(Vector{Float64} <: Q, " ", Vector{Int} <: Q, " ", Vector{AbstractFloat} <: Q); println([e.member for e in getfield(Base.typename(Vector), :memberships) if e.instance === Q])
