# V01: plain Julia v1.13.2, for comparison: the same questions with an abstract type in place of a trait.
abstract type X end
struct S <: X end
struct D <: X end
println("Union{X,S} === X                         => ", Union{X, S} === X)
println("Vector{Union{X,S}} === Vector{X}         => ", Vector{Union{X, S}} === Vector{X})
println("typeof([S(), D()])                       => ", typeof([S(), D()]))
A = Vector{T} where {X <: T <: X}
println("A = Vector{T} where X<:T<:X; A == Vector{X} => ", A == Vector{X}, "; Vector{Union{X,S}} <: A => ", Vector{Union{X, S}} <: A)
println("zero(Union{Int,Float64})                 => ", zero(Union{Int, Float64}))
f(x::T, y::T) where {T} = T
println("f(x::T,y::T) at (1, 2.0)                 => ", try f(1, 2.0) catch e; "MethodError" end)
g(x::T, y::T, v::Vector{T}) where {T} = T
println("g(x::T,y::T,::Vector{T}) at (1,2.0,Real[]) => ", g(1, 2.0, Real[]))
h(xs::T...) where {T} = T
println("h(xs::T...) at (1, 2.0)                  => ", try h(1, 2.0) catch e; "MethodError" end)
k(t::Tuple{Vararg{T}}) where {T} = T
println("k(::Tuple{Vararg{T}}) at (1, 2.0)        => ", try k((1, 2.0)) catch e; "MethodError" end)
println("Tuple{Int,Float64} <: NTuple{2,T} where T => ", Tuple{Int, Float64} <: (NTuple{2, T} where {T}))
pv(::Val{T}) where {T} = Vector{T}()
println("pv(Val(1))                               => ", try pv(Val(1)) catch e; nameof(typeof(e)) end)
abstract type Sized end
sz(x) = 0
helper(x::Int) = 1; helper(x::Float64) = 2; helper(x::String) = 3
struct S3 <: Sized; x::Any; end
sz(s::S3) = helper(s.x)
println("return_types(sz,(S3,)) 3 methods         => ", Base.return_types(sz, (S3,)))
helper(x::Symbol) = 4
println("after a fourth: return_types             => ", Base.return_types(sz, (S3,)), "; sz(S3(:a)) => ", sz(S3(:a)))
dbl(x::Float64) = 2x; dbl(::Missing) = missing
println("hasmethod(dbl, Tuple{Union{Float64,Missing}}) => ", hasmethod(dbl, Tuple{Union{Float64, Missing}}))
println("Val{1} <: Val{T} where T<:Number          => ", Val{1} <: (Val{T} where {T <: Number}))
m(::Vector{T}) where {T} = (isconcretetype(T), Missing <: T, nonmissingtype(T))
println("m(Vector{Union{Int,Missing}})            => ", m(Union{Int, Missing}[]))
