# m440 (E-855): plain bounds in fields, no set anywhere: the same output on v1.13.2, `next` and the fix.      plain.jl
struct P{T<:Real}; x::T; end; struct P2{T,S<:AbstractVector{<:T}}; x::S; end; struct P3{A,B>:A}; x::Int; end; abstract type AP{T<:Real} end; struct PS{T} <: AP{T}; x::T; end
struct A{T}; v::Union{Nothing,P{T}}; end; struct B{T}; v::P{T}; n::Vector{B{T}}; a::A{T}; end; struct C{T,S}; v::P2{T,S}; w::P2{T,Vector{S}}; end; struct D{T}; v::P3{T,Real}; end
struct E{T}; v::PS{T}; w::Tuple{Int8,P{T}}; end; mutable struct F{T}; a::Vector{P{T}}; b::T; end; struct G{T}; v::NamedTuple{(:a,),T}; end; struct H{T}; v::Tuple{T,P{Int}}; n::NTuple{T,Int}; end
sh(f) = try T = f(); T isa DataType && isconcretetype(T) ? (T, fieldtypes(T), sizeof(T), isbitstype(T), [fieldoffset(T, i) for i in 1:fieldcount(T)], sizeof(Vector{T}(undef, 2))) : (T, fieldtypes(T)) catch e; sprint(showerror, e) end
for X in (Int, String, Real, Any, Vector{Int}, 3, Union{}, Union{Int,String}, Tuple{Int}), W in (A, B, D, E, F, G, H); println(sh(() -> W{X})); end
for X in (Int, Real, Any, String), Y in (Vector{Int}, Vector{Any}, Int, String); println(sh(() -> C{X,Y}), sh(() -> C{X,Y}.body), sh(() -> C{S,Y} where S)); end
