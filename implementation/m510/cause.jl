# m510: the cause of finding 510, asked directly. The absence of `Vector{HT} <: Q` has its edge at the signature of the missing
# membership's method; the family's method meets it only once HT is in R, and is inserted before. So on the baseline the old
# code is dropped when the family is declared again after `R HT` (its method is inserted then), not by `R HT`.      cause.jl
using TraitWorld
@trait Q; @trait R; struct HT end
g() = Vector{HT} <: Q; c() = Base.invokelatest(g)
met() = length(Base.methods(Core.implements, Tuple{Type{Q},Type{Vector{HT}}}))
println("before: ", c(), ", methods at the absence's signature: ", Base.invokelatest(met))
@implement Q Vector{T} where {T<:R}
println("the family: ", c(), ", methods: ", Base.invokelatest(met))
@implement R HT
println("the element: ", c(), ", methods: ", Base.invokelatest(met), ", new code: ", Vector{HT} <: Q)
delete_membership(Q, Vector{T} where {T<:R}); @implement Q Vector{T} where {T<:R}
println("the family again: ", c())
