# The new rules by hand, without the tool: what code makes of them. Findings 1247 to 1256; 1253's first half ends the session, so it is crash.jl.
using TraitWorld
p(id, n, x) = println(rpad(id, 6), rpad(n, 78), x)
r(f) = try f() catch e; nameof(typeof(e)) end

@trait A1; @implement A1 Tuple{Int}
h(::A1) = :member; h(::Any) = :other; k1(x) = h(x[]::Tuple{Any})
p(1247, "typeintersect(Tuple{Any}, A1), (1,) isa A1", (typeintersect(Tuple{Any}, A1), (1,) isa A1))
p(1247, "the method for (1,): compiled behind ::Tuple{Any}, and by itself", (k1(Ref{Any}((1,))), h((1,))))

@trait A2; @implement A2 Int
p(1248, "Vector{Union{A2,Int}} <: (Vector{T} where A2<:T<:A2), and <: Vector{A2}", (Vector{Union{A2,Int}} <: (Vector{T} where A2<:T<:A2), Vector{Union{A2,Int}} <: Vector{A2}))
p(1248, "the same by declared types", (Base.subtype_declared(Vector{Union{A2,Int}}, Vector{T} where A2<:T<:A2), Base.same_type(Vector{A2}, Vector{T} where A2<:T<:A2)))

@trait A3; @trait B3 <: A3; struct W3{T<:A3} end
p(1249, "B3 <: A3, W3{B3}", (B3 <: A3, W3{B3}))
@implement A3 B3
r(() -> delete_membership(A3, B3))      # (refused since stage rel)
p(1249, "after @implement A3 B3 and delete_membership(A3, B3)", (B3 <: A3, r(() -> W3{B3})))

@trait A4; @trait B4 <: A4; @implement B4 Type{Int}
p(1250, "Int isa B4, B4 <: All{A4,B4}, Int isa All{A4,B4}", (Int isa B4, B4 <: All{A4,B4}, Int isa All{A4,B4}))

@trait A5; @trait B5{T}; struct S5 <: B5{Int} end
@implement B5{Int} S5
@implement A5 S5
@implement B5{Float64} A5
q(::B5{Float64}) = :float; q(::Any) = :other; k5(x) = q(x[]::A5)
p(1251, "S5 <: A5, A5 <: B5{Float64}, S5 <: B5{Float64}", (S5 <: A5, A5 <: B5{Float64}, S5 <: B5{Float64}))
p(1251, "the method at B5{Float64} for S5(): compiled behind ::A5, and by itself", (k5(Ref{Any}(S5())), q(S5())))
@trait C5{T<:Int}; struct W5{T} end
@implement C5{T} W5{T} where {T}
p(1251, "W5{Any} <: W5, W5 <: (C5{T} where T), W5{Any} <: (C5{T} where T)", (W5{Any} <: W5, W5 <: (C5{T} where T), W5{Any} <: (C5{T} where T)))

@trait A6; struct W6{T} end
p(1252, "Vector{All{A6,W6{Int}}} <: Vector{All{A6,W6}}, a value of it isa that", (Vector{All{A6,W6{Int}}} <: Vector{All{A6,W6}}, Vector{All{A6,W6{Int}}}() isa Vector{All{A6,W6}}))
p(1252, "(1,) isa Tuple{All{T,Int}} where T; tmerge above both", ((1,) isa (Tuple{All{T,Int}} where T), (All{T,Vector{T}} where T) <: Base.Compiler.tmerge(Base.Compiler.JLTypeLattice(), Int, All{T,Vector{T}} where T)))

@trait A7; struct W7{T<:A7} end
@implement A7 Type{Any}
f7() = W7{Type{Any}}
r(f7)
delete_membership(A7, Type{Any})
p(1253, "W7{Type{Any}} after the membership is taken back: old code, and fresh", (r(f7), r(() -> W7{Type{Any}})))

@trait A8; struct W8{T<:A8} end; struct P8{T<:Real} end
p(1254, "Vector{W8{T} where Int<:T<:Int}; with a plain bound, Vector{P8{T} where String<:T<:String}", (r(() -> Vector{W8{T} where Int<:T<:Int}), r(() -> Vector{P8{T} where String<:T<:String})))
@trait C8; struct V8{T<:C8} end
@implement C8 Int
t8 = V8{Int}; u8 = Tuple{V8{Int},T} where T
delete_membership(C8, Int)
p(1254, "types made before the removal, as a parameter: V8{Int}, and Tuple{V8{Int},T} where T", (r(() -> Vector{t8}), r(() -> Vector{u8})))

@trait AA; abstract type BA{T} end; struct SA <: BA{AA} end
J() = typejoin(BA{T} where T>:Int, SA)
p(1256, "typejoin(BA{T} where T>:Int, SA)", J())
@implement AA Int
p(1256, "the same after @implement AA Int", J())
p(1256, "by declared types: SA, and its supertype BA{AA}, under BA{T} where T>:Int", (Base.subtype_declared(SA, BA{T} where T>:Int), Base.subtype_declared(BA{AA}, BA{T} where T>:Int)))

# (last: an overflowed stack may leave the session in any state)
@trait A9; abstract type B9 end; struct W9{T,Q<:T} end
p(1255, "typeintersect(W9, W9{Type{T},Type{Union{T,A9}}} where T<:B9)", r(() -> typeintersect(W9, W9{Type{T},Type{Union{T,A9}}} where T<:B9)))
