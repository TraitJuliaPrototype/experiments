# the stack overflow of the conditional membership, reduced    julia so.jl
using TraitWorld
top(e, bt) = (println("  RAISES ", typeof(e)); st = stacktrace(bt); for f in st[1:min(end, 14)]; println("    ", first(string(f), 260)); end)
struct A1{T}; x::T; end
struct A2{T}; x::T; end
struct A3{T}; x::T; end
struct A4{T}; x::T; end
Base.:(==)(a::A1, b::A1) = (a.x == b.x)::Bool
Base.:(==)(a::A2{T}, b::A2{T}) where {T} = (a.x == b.x)::Bool
Base.:(==)(a::A3{T}, b::A3{T}) where {T <: Base.Equatable} = (a.x == b.x)::Bool
Base.:(==)(a::A4, b::A4) = (a.x == b.x)::Bool
Base.:(==)(a::A4, b) = (a.x == b)::Bool
Base.:(==)(a, b::A4) = (a == b.x)::Bool
for S in (:A1, :A2, :A3, :A4)
    println(S); try @eval @implement Base.Equatable $S{T} where {T <: Base.Equatable}
        println("  joined ", (@eval $S{Float64} <: Base.Equatable, $S{Vector{Int}} <: Base.Equatable, $S{$S{Int}} <: Base.Equatable)) catch e; top(e, catch_backtrace()) end
end
