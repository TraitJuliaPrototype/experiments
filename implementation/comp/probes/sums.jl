module P
using TraitWorld
@warn_not_fully_typed @trait_module
struct M{T<:FloatLike}; v::T; e::T; end
f1(xs::I) where {T<:FloatLike, I<:Reiterable{M{T}}} = @assume sum(x -> x.v / x.e, xs)::T
f2(xs::Reiterable{M{T}}) where {T<:FloatLike} = @assume sum(x -> x.v / x.e, xs)::T
f3(xs::AbstractVector{M{T}}) where {T<:FloatLike} = @assume sum(x -> x.v / x.e, xs)::T
f4(xs::Vector{M{T}}) where {T<:FloatLike} = @assume sum(x -> x.v / x.e, xs)::T
f5(xs::Reiterable{M{T}}) where {T<:FloatLike} = @assume sum(x.v / x.e for x in xs)::T
function f6(xs::Reiterable{M{T}})::T where {T<:FloatLike}
    s = zero(T)
    for x in xs; s += x.v / x.e; end
    return s
end
f7(xs::Vector{T}) where {T<:FloatLike} = map(x -> x * x, xs)
f8(xs::Vector{T}) where {T<:FloatLike} = @assume map(x -> x * x, xs)::Vector{T}
f9(xs::Vector{T}) where {T<:FloatLike} = @assume (xs .* xs)::Vector{T}
f10(xs::Vector{T}) where {T<:FloatLike} = sort(xs)
f11(xs::Vector{T}) where {T<:FloatLike} = [x * x for x in xs]
f12(xs::Reiterable{T}) where {T<:FloatLike} = collect(xs)
f13(xs::Reiterable{T}) where {T<:FloatLike} = T[x * x for x in xs]
f14(xs::Indexable{T}) where {T<:FloatLike} = T[x * x for x in xs]
f15(xs::AbstractVector{T}) where {T<:FloatLike} = xs[1] + xs[length(xs)]
f16(xs::Indexable{T}) where {T<:FloatLike} = xs[firstindex(xs)] + xs[firstindex(xs) + length(xs) - 1]
f17(xs::AbstractVector{T}) where {T<:FloatLike} = @assume sort(xs)::Vector{T}
f18(xs::Vector{T}) where {T<:FloatLike} = sum(xs)
f19(xs::Vector{T}) where {T<:FloatLike} = xs[1:2]
f20(xs::Vector{T}) where {T<:FloatLike} = view(xs, 1:2)
f21(xs::Vector{T}, ys::Vector{T}) where {T<:FloatLike} = (s = zero(T); for (x, y) in zip(xs, ys); s += x * y; end; s)
f22(xs::Vector{T}) where {T<:FloatLike} = (s = zero(T); for (i, x) in enumerate(xs); s += x * oftype(x, i); end; s)
f23(xs::Vector{T}) where {T<:FloatLike} = (ys = copy(xs); push!(ys, zero(T)); reverse!(ys); ys)
f24(xs::Vector{T}) where {T<:FloatLike} = (ys = similar(xs); for i in eachindex(xs, ys); ys[i] = xs[i]; end; ys)
f25(x::T, n::Int) where {T<:FloatLike} = fill(x, n)
f26(x::T, n::Int) where {T<:FloatLike} = Vector{T}(undef, n)
f27(f::Callable{Tuple{T},T}, xs::Vector{T}) where {T<:FloatLike} = @assume map(f, xs)::Vector{T}
f28(f::Callable{Tuple{T},T}, xs::Vector{T}) where {T<:FloatLike} = T[f(x) for x in xs]
(f29(f::Callable{Tuple{T},T}, x::T)::T) where {T<:FloatLike} = f(x)
f30(x::T) where {T<:FloatLike} = f29(y -> y + x, x)
const RUNS = [() -> f1([M(1.0, 2.0)]), () -> f3([M(1.0, 2.0)]), () -> f5([M(1.0, 2.0)]), () -> f12([1.0, 2.0]), () -> f13([1.0, 2.0]), () -> f14([1.0, 2.0]), () -> f15([1.0, 2.0]), () -> f7([1.0, 2.0])]
end
