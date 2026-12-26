# P04: an associated type defined by an equation of Self (traits §3.2): T = eltype(Self). The equation is a call of a
# function, and a function's methods change. What holds the parameter to the function afterwards?
include("common.jl")
struct Bag; xs::Vector{Float64}; end
Base.eltype(::Type{Bag}) = Float64
Base.iterate(b::Bag, i::Int = 1) = i > length(b.xs) ? nothing : (b.xs[i], i + 1)
tr(() -> (@eval @implement Iterable{Float64} Bag), "@implement Iterable{Float64} Bag")
total(xs::Iterable{T}) where {T} = (s = zero(T); for x in xs; s += x; end; (T, s))
b = Bag([1.0, 2.0])
tr(() -> total(b), "total(b) before")
tr(() -> (Bag <: Iterable{Float64}, eltype(Bag)), "Bag <: Iterable{Float64}, eltype")
d = Dynamic{Iterable{Float64}}(b)
tr(() -> (eltype(d), eltype(typeof(d))), "eltype of the box")
println("--- the equation's function gets a new method")
tr(() -> (@eval Base.eltype(::Type{Bag}) = Float32), "Base.eltype(::Type{Bag}) = Float32")
tr(() -> (Bag <: Iterable{Float64}, Bag <: Iterable{Float32}, eltype(Bag)), "<: Iterable{Float64}, {Float32}, eltype")
tr(() -> total(b), "total(b) after")
tr(() -> (eltype(d), eltype(unwrap(d))), "eltype(box), eltype(object)")
tr(() -> Dynamic{Iterable{Float64}}(Bag([3.0])), "a new box at Iterable{Float64}")
el(xs::Iterable{T}) where {T} = (T, eltype(xs))
tr(() -> el(b), "(T, eltype(xs)) in one method")
println("--- a family: the parameter stated as a type expression, the equation checked at first use")
struct W{T}; xs::Vector{T}; end
Base.eltype(::Type{W{T}}) where {T} = T
Base.iterate(w::W, i::Int = 1) = i > length(w.xs) ? nothing : (w.xs[i], i + 1)
tr(() -> (@eval @implement Iterable{T} W{T} where {T}), "@implement Iterable{T} W{T} where T")
tr(() -> total(W([1, 2])), "total(W{Int})")
tr(() -> (@eval Base.eltype(::Type{W{Int8}}) = Int), "eltype(::Type{W{Int8}}) = Int, before its first use")
tr(() -> (W{Int8} <: Iterable{Int8}, W{Int8} <: Iterable{Int}), "W{Int8} <: Iterable{Int8}, {Int}")
tr(() -> total(W(Int8[1, 2])), "total(W{Int8})")
