module P
using TraitWorld
@warn_not_fully_typed @trait_module
two(x::T) where {T} = (1, x)
f1(x::Vector{T}) where {T} = ((i, y) = two(x[1]); i + 1)
f2(x::Vector{T}...) where {T} = ((i, y) = two(x[1][1]); i + 1)
f3(x::Vector{T}...) where {T} = f1(x[1])
f4(xs::Vector{Int}...) = ((i, y) = two(xs[1][1]); i + y)
f5(f::Callable{Tuple{T},T}, x::T...) where {T} = f(x[1])
f6(x::T...) where {T} = f5(y -> y, x...)
f7(f::Callable{Tuple{T},T}, x::T) where {T} = f(x)
f8(x::T) where {T} = f7(y -> y, x)
f9(f::Callable{Tuple{T},T}, x::Vector{T}) where {T} = f(x[1])
f10(x::T...) where {T} = f9(y -> y, T[x...])
end
