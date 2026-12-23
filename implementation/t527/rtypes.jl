# t527 (E-914): what inference knows of a value after an assertion, a store and an `invoke`, in the usual forms of trait code; compared between trees.
using TraitWorld
@trait Q; @trait P{T}
struct A; v::Int; end; struct B; v::Float64; end; struct N; v::String; end; struct W{T}; v::T; end; abstract type Ab end; struct A2 <: Ab; v::Int; end; struct N2 <: Ab; v::Int; end
@implement Q A
@implement Q B
@implement Q A2
@implement Q W{T} where {T<:Real}
@implement P{Int} A
mutable struct Hx{V}; x::V; end; struct HoldI; q::Q; end; struct HoldN; q::Union{Nothing,Q}; end; val(x::Q) = x.v
for (V, T) in ((Union{Nothing,A}, Q), (Union{Missing,A}, Q), (Union{Nothing,A,B}, Q), (Union{Nothing,A,B}, Union{Nothing,Q}), (Union{A,N}, Q), (Union{A,N}, Union{Nothing,Q}), (Union{A,Int}, Q), (Union{A,String}, Q), (Union{A,Symbol}, Q),
        (Union{Nothing,Q}, Q), (Union{Int,Q}, Q), (Any, Q), (Ab, Q), (Union{Nothing,Ab}, Q), (Union{W{Int},W{String}}, Q), (Union{Nothing,W{<:Real}}, Q), (Union{Nothing,W}, Q), (Union{Vector{Int},A}, Q),
        (Union{A,N}, P{Int}), (Union{A,B}, P{Int}), (Union{Nothing,A}, P{Int}), (Tuple{Union{Nothing,A},Int}, Tuple{Q,Int}), (Tuple{Union{A,N},Union{B,N}}, Tuple{Q,Q}), (Union{Tuple{A,Int},Tuple{N,Int}}, Tuple{Q,Int}),
        (Union{Tuple{A},Tuple{A,A}}, Tuple{Q}), (Union{Nothing,Tuple{A,Int}}, Tuple{Q,Int}), (Tuple{Vararg{Union{Nothing,A}}}, Tuple{Vararg{Q}}), (Union{Nothing,Vector{A}}, Vector{<:Q}), (Union{Vector{A},Vector{N}}, Vector{<:Q}), (Union{Vector{A},Vector{Int}}, Vector{<:Q}),
        (Vector{<:Union{A,N}}, Vector{<:Q}), (Union{Type{A},Type{N}}, Type{<:Q}), (Union{Nothing,Type{A}}, Type{<:Q}), (Type, Type{<:Q}))
    f(r) = r.x::T
    g(r) = invoke(tuple, Tuple{T}, r.x)
    println(rpad("$V :: $T", 72), only(Base.return_types(x -> (x.x::T), (Hx{V},))), "  invoke ", only(Base.return_types(r -> invoke(identity, Tuple{T}, r.x), (Hx{V},))))
end
for (n, f, V) in (("stored in a field", r -> HoldI(r.x).q, Union{Nothing,A}), ("stored in a field of a union", r -> HoldN(r.x).q, Union{Nothing,A}), ("field's value", r -> HoldI(r.x).q.v, Union{Nothing,A}), ("invoke, its field", r -> invoke(val, Tuple{Q}, r.x), Union{Nothing,A}), ("a call", r -> val(r.x), Union{Nothing,A}),
        ("in a loop", r -> (s = 0; for x in r.x; x === nothing || (s += (x::Q).v); end; s), Vector{Union{Nothing,A}}), ("sum", r -> sum(x -> (x::Q).v, r.x), Vector{Union{A,N}}))
    println(rpad(n * " " * string(V), 72), only(Base.return_types(f, (Hx{V},))))
end
