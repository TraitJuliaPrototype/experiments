# The answers that compare.sh found changed from no to yes, one program of each shape.
using TraitWorld
@trait X; @trait Y <: X; abstract type A end; struct S end
println("X and not Int in X: ", (Vector{X} <: (Vector{T} where Int<:T<:X), (Vector{T} where X<:T<:X) <: (Vector{T} where Int<:T<:X), Vector{A} <: (Vector{T} where Int<:T<:A), (Vector{T} where A<:T<:A) <: (Vector{T} where Int<:T<:A)))
println("All{X,Union{S,Int}} and Int: ", (typeintersect(All{X,Union{S,Int}}, Int), typeintersect(All{X,Int}, Int), All{X,Int} <: Int, All{X,Int} <: All{X,Union{S,Int}}))
@implement X Tuple{Real}
println("Tuple{X} and X, Tuple{Real} in X: ", typeintersect(Tuple{X}, X), " ", typeintersect(Tuple{String}, X))
@trait Z; struct W{T<:Int,Q<:Z} end
@implement Z Type{Type{Z}}
println("typeintersect(W{T,Type{Type{Z}}} where T, W): ", try typeintersect(W{T,Type{Type{Z}}} where T, W) catch e; sprint(showerror, e) end)
println("the two wrong ranges, at X and at A: ", (Vector{X} <: (Vector{T} where X<:T<:Int), (Vector{T} where X<:T<:X) <: (Vector{T} where X<:T<:Int), Vector{A} <: (Vector{T} where A<:T<:Int), (Vector{T} where A<:T<:A) <: (Vector{T} where A<:T<:Int)))
@trait V{T}
println("finding 1252, Vector{All{A,V{Int}}} under Vector{All{A,V}}, and under the variable between All{A,V} and itself: ", (Vector{All{A,V{Int}}} <: Vector{All{A,V}}, Vector{All{A,V{Int}}} <: (Vector{T} where All{A,V}<:T<:All{A,V}), Vector{All{A,V{Int}}}() isa Vector{All{A,V}}, Vector{All{A,V{Int}}}() isa (Vector{T} where All{A,V}<:T<:All{A,V})))
