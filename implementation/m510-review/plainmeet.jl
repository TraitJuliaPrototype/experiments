# m510-review: `typeintersect`, `<:` and `morespecific` of random plain types (no set): the answers, for a comparison with v1.13.2 line by line, and the time of a meet.    plainmeet.jl <seed> <n>
using Random; const X = Xoshiro(parse(Int, ARGS[1])); pick(v) = rand(X, v)
struct Bo{T<:Real}; end; struct B2{T,S<:AbstractVector{T}}; end; abstract type AB{T<:Integer} end; struct SB{T<:Integer} <: AB{T} end; struct No{T}; x::Union{Nothing,Bo{T}}; end
const TV = [TypeVar(:T), TypeVar(:S, Real), TypeVar(:U, AbstractVector)]
at() = pick(Any[Int, Float64, Real, Integer, String, Any, Nothing, Union{Int,String}, Vector{Int}, AbstractVector, Bo, SB, AB, TV..., TV...])
function ty(n)
    n == 0 && return at(); r = rand(X, 1:12)
    try r == 1 ? Vector{ty(n - 1)} : r == 2 ? Type{ty(n - 1)} : r <= 4 ? Tuple{ty(n - 1),ty(n - 1)} : r == 5 ? Union{ty(n - 1),ty(n - 1)} : r == 6 ? Bo{ty(0)} : r == 7 ? SB{ty(0)} : r == 8 ? AB{ty(0)} : r == 9 ? No{ty(n - 1)} : r == 10 ? Tuple{ty(n - 1),Vararg{ty(n - 1)}} : r == 11 ? B2{ty(0),ty(0)} : at() catch; at() end
end
close_(t) = (for v in reverse(TV); t = UnionAll(v, t); end; t)
const PR = [(close_(ty(3)), close_(ty(3))) for _ in 1:parse(Int, ARGS[2])]
t = @elapsed for (a, b) in PR; typeintersect(a, b); end; t = @elapsed for _ in 1:3, (a, b) in PR; typeintersect(a, b); end
for (a, b) in PR; println(typeintersect(a, b), " ; ", a <: b, " ", ccall(:jl_type_morespecific, Cint, (Any, Any), a, b)); end
println(stderr, "ns per meet ", round(1e9t / 3length(PR)))
