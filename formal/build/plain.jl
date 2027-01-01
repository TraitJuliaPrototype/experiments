# Plain Julia, v1.13.2 and the build: which of two methods is taken where neither signature holds the other (E-1031).
abstract type X end; struct M <: X end; struct S <: X end; struct N end
struct Vec{T}; a::T; b::T; end
w(f, a...) = try string("line ", which(f, typeof(a)).line) catch e; first(sprint(showerror, e), 60) end
f1(x::T, y::T) where {T} = 1
f1(x::T, y::X) where {T} = 2
println("f(T,T) | f(T,X)            at (M,M): ", w(f1, M(), M()))
f2(x::M, y::Q, z::Q) where {Q} = 1
f2(x::M, y::M, z::Q) where {Q} = 2
println("f(M,Q,Q) | f(M,M,Q)        at (M,M,M): ", w(f2, M(), M(), M()))
f3(x::T, y::T) where {T<:X} = 1
f3(x::M, y::Any) = 2
println("f(T,T) T<:X | f(M,Any)     at (M,M): ", w(f3, M(), M()))
f4(x::T, y::T) where {T} = 1
f4(x::M, y::Any) = 2
println("f(T,T) | f(M,Any)          at (M,M): ", w(f4, M(), M()))
f5(x::Vec{T}, y::T) where {T} = 1
f5(x::Vec{T}, y::X) where {T} = 2
println("f(Vec{T},T) | f(Vec{T},X)  at (Vec{M},M): ", w(f5, Vec(M(),M()), M()))
f6(x::T, y::T) where {T<:X} = 1
f6(x::M, y::X) = 2
println("f(T,T) T<:X | f(M,X)       at (M,M): ", w(f6, M(), M()))
f7(x::T, y::T) where {T<:X} = 1
f7(x::X, y::M) = 2
println("f(T,T) T<:X | f(X,M)       at (M,M): ", w(f7, M(), M()))
f8(x::T, y::T) where {T} = 1
f8(x::Any, y::M) = 2
println("f(T,T) | f(Any,M)          at (M,M): ", w(f8, M(), M()))
f9(x::T, y::T) where {T<:X} = 1
f9(x::Q, y::M) where {Q<:X} = 2
println("f(T,T) T<:X | f(Q,M) Q<:X  at (M,M): ", w(f9, M(), M()))
# a union beside an abstract type or another union
abstract type Ab end; struct P end; struct R <: Ab end
g1(x::Union{P,R}) = 1
g1(x::Ab) = 2
println("f(Union{P,R}) | f(Ab)                at (R): ", w(g1, R()))
g2(x::Union{P,R}) = 1
g2(x::Union{N,R}) = 2
println("f(Union{P,R}) | f(Union{N,R})        at (R): ", w(g2, R()))
g3(x::Union{P,R}, y::Vec{T}) where {T} = 1
g3(x::T, y::Vec{<:Any}) where {T<:Ab} = 2
println("f(Union{P,R},Vec{T}) | f(T,Vec) T<:Ab at (R,Vec): ", w(g3, R(), Vec(1,1)))
g4(x::Union{P,R}, y::Any) = 1
g4(x::Ab, y::P) = 2
println("f(Union{P,R},Any) | f(Ab,P)          at (R,P): ", w(g4, R(), P()))
g5(x::Union{P,Ab}) = 1
g5(x::Union{N,R}) = 2
println("f(Union{P,Ab}) | f(Union{N,R})       at (R): ", w(g5, R()))
# a type beside an abstract type that it is declared under, at other parameters
abstract type Am{T} end; struct Va{T} <: Am{T}; a::T; end
k1(x::Va{T}) where {T} = 1
k1(x::Am{X}) = 2
println("f(Va{T}) | f(Am{X}), Va{T} <: Am{T}       at (Va{X}): ", w(k1, Va{X}(M())))
k2(x::Va{T}, y::Any) where {T} = 1
k2(x::Am{X}, y::M) = 2
println("f(Va{T},Any) | f(Am{X},M)                 at (Va{X},M): ", w(k2, Va{X}(M()), M()))
k3(x::Vec{Va{T}}) where {T} = 1
k3(x::Vec{<:Am{X}}) = 2
println("f(Vec{Va{T}}) | f(Vec{<:Am{X}})           at (Vec{Va{X}}): ", w(k3, Vec(Va{X}(M()), Va{X}(M()))))
k4(x::T) where {T<:Union{P,R}} = 1
k4(x::Ab) = 2
println("f(T) T<:Union{P,R} | f(Ab)                at (R): ", w(k4, R()))
