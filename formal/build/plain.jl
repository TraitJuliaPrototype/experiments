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
