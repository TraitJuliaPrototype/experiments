# t527: what inference gives of random plain types (no set) at an assertion, an `invoke`, a call and a new object's field: compared with v1.13.2 line by line.
#     plaininfer.jl <seed> <n>
using Random; const X = Xoshiro(parse(Int, ARGS[1])); pick(v) = rand(X, v)
struct Bo{T<:Real}; end; struct B2{T,S<:AbstractVector{T}}; end; abstract type AB{T<:Integer} end; struct SB{T<:Integer} <: AB{T} end; struct No{T}; x::Union{Nothing,Bo{T}}; end
const TV = [TypeVar(:T), TypeVar(:S, Real), TypeVar(:U, AbstractVector)]
at() = pick(Any[Int, Float64, Real, Integer, String, Any, Nothing, Union{Int,String}, Vector{Int}, AbstractVector, Bo, SB, AB, TV..., TV...])
function ty(n)
    n == 0 && return at(); r = rand(X, 1:12)
    try r == 1 ? Vector{ty(n - 1)} : r == 2 ? Type{ty(n - 1)} : r <= 4 ? Tuple{ty(n - 1),ty(n - 1)} : r == 5 ? Union{ty(n - 1),ty(n - 1)} : r == 6 ? Bo{ty(0)} : r == 7 ? SB{ty(0)} : r == 8 ? AB{ty(0)} : r == 9 ? No{ty(n - 1)} : r == 10 ? Tuple{ty(n - 1),Vararg{ty(n - 1)}} : r == 11 ? B2{ty(0),ty(0)} : at() catch; at() end
end
close_(t) = (for v in reverse(TV); t = UnionAll(v, t); end; t)
mutable struct Hx{V}; x::V; end; struct Hf{V}; x::V; end
for i in 1:parse(Int, ARGS[2])
    V, T = close_(ty(2)), close_(ty(2)); iseven(i) && (V = Union{V, T, close_(ty(1))})     # (every second one meets)
    (V === Union{} || T === Union{}) && continue
    g = Symbol(:g, i); n = eval(:(function $g end; $g(x::$T) = x; $g(x) = 1; $g)); mk = eval(:($(Symbol(:mk, i))(x) = $(Expr(:new, :(Hf{$T}), :x))))
    r(f) = try string(only(Base.return_types(f, (Hx{V},)))) catch e; string(nameof(typeof(e))) end
    println(V, " ; ", T, " ; ", Base.invokelatest(r, x -> x.x::T), " ; ", Base.invokelatest(r, x -> invoke(n, Tuple{T}, x.x)), " ; ", Base.invokelatest(r, x -> n(x.x)), " ; ", Base.invokelatest(r, x -> mk(x.x).x))
end
