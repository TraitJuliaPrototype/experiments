# Plain Julia's violations by hand, for v1.13.2 (they are in the build too). `session`: each line of it in a session of its own.
p(id, n, x) = println(rpad(id, 8), rpad(n, 92), x)
U = Union{T,Int} where T; V = Vector{T} where Int<:T<:Int
p("1236", "Type{Vector{Int}} <: DataType, V isa Type{Vector{Int}}, V isa DataType  (V: Vector{T} where Int<:T<:Int)", (Type{Vector{Int}} <: DataType, V isa Type{Vector{Int}}, V isa DataType))
p("hash", "U == Any, U isa Type{Any}, hash(U) == hash(Any)  (U: Union{T,Int} where T)", (U == Any, U isa Type{Any}, hash(U) == hash(Any)))
g(::T, ::T) where {T} = 1; g(::Any, ::Any) = 0; f() = g(T where T, Int)
p("call", "g(T where T, Int) with g(::T,::T) where T = 1: compiled, and at top level", (f(), g(T where T, Int)))
struct W{T<:Int} end
p("join", "typejoin(W, W{<:Float64}) for W{T<:Int}; W{<:Float64} under it", (typejoin(W, W{<:Float64}), W{<:Float64} <: typejoin(W, W{<:Float64})))
abstract type A end; abstract type B end
p("range", "Tuple{B} <: (Tuple{T} where B<:T<:A), that <: Tuple{A}, Tuple{B} <: Tuple{A}", (Tuple{B} <: (Tuple{T} where B<:T<:A), (Tuple{T} where B<:T<:A) <: Tuple{A}, Tuple{B} <: Tuple{A}))
p("union", "Vector <: (Vector{<:Union{T,Int}} where T), Vector{Vector{<:Int}}() isa that", (Vector <: (Vector{<:Union{T,Int}} where T), Vector{Vector{<:Int}}() isa (Vector{<:Union{T,Int}} where T)))
struct G{T,Q<:Union{Int,T}} end
p("union", "G{G} <: G for G{T,Q<:Union{Int,T}}", G{G} <: G)
p("Type", "Type{Tuple{T} where T<:Int} <: Type{Tuple{Int}}, that <: (Type{Tuple{T}} where T), the first under the third",
  (Type{Tuple{T} where T<:Int} <: Type{Tuple{Int}}, Type{Tuple{Int}} <: (Type{Tuple{T}} where T), Type{Tuple{T} where T<:Int} <: (Type{Tuple{T}} where T)))
I = typeintersect(Tuple{Integer,Vararg{Signed}}, Tuple{Vararg{T}} where T); x = (UInt8(1),)
p("vararg", "(UInt8(1),) in Tuple{Integer,Vararg{Signed}}, in Tuple{Vararg{T}} where T, in their intersection", (x isa Tuple{Integer,Vararg{Signed}}, x isa (Tuple{Vararg{T}} where T), x isa I))
