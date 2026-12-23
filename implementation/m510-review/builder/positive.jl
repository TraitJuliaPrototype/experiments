# m510 (E-885), finding 526: "it holds", folded in compiled code, rests on the element's membership too: the code is asked after
# that one is taken back, and in a world before it.      positive.jl
using TraitWorld
@trait Q; @trait R; struct HT end
late() = Vector{HT} <: Q; g() = Vector{HT} <: Q
@implement Q Vector{T} where {T<:R}
w = Base.get_world_counter()
@implement R HT
println("compiled after both: ", Base.invokelatest(g), "; late, in the world before the element: ", (Base.invokelatest(late), Base.invoke_in_world(w, late))[2], ", wanted false")
delete_membership(R, HT)
println("the element taken back: ", Base.invokelatest(g), ", wanted false; new code: ", Vector{HT} <: Q)
