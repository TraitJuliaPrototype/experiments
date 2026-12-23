# m510-review: an internal error of inference with no trait: static parameters of a method at a Vararg that a call gives nothing.   plainva.jl  (also on v1.13.2)
struct W{T}; x::Int; end; abstract type AS{T} end; struct Su{T} <: AS{T}; x::Int; end; const BOX = Vector{Any}(undef, 3)
g(x::AS, ys::W{T}...) where {T} = (1, @isdefined(T) ? T : 0)
g3(x::AS, ys::W{T}...) where {T<:Real} = (1, @isdefined(T) ? T : 0); g3(x::Vector, y::Int) = 3
c1() = g(BOX[1]); c2() = g(BOX[1]::Union{AS,Int}); c3() = g3(BOX[1]); c4() = g(BOX[1]::AS); c5() = g(BOX[1]::Union{Su,Int}); c6() = g(BOX[1], BOX[2]); c7() = g(BOX[1]::Union{AS,Vector,Int})
BOX[1] = Su{Int}(1); BOX[2] = W{Int}(1)
for f in (c1, c2, c3, c4, c5, c6, c7); println(f, " ", try Base.invokelatest(f) catch e; typeof(e) end); end
