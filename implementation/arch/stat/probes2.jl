# a second round of small readings (probes.jl)
module Statistics
using TraitWorld; @warn_not_fully_typed @trait_module
export q1, q2, q3, q4, q5, q6, q7, q8, q9, q10, q11, q12
(q1(x::Union{Nothing, T})::T) where {T <: FloatLike} = x === nothing ? throw(ArgumentError("empty")) : x
(q2(x::Union{Nothing, T})::T) where {T <: FloatLike} = x isa Nothing ? throw(ArgumentError("empty")) : x
(q3(x::Union{Nothing, T})::T) where {T} = x === nothing ? throw(ArgumentError("empty")) : x
(q4(x::Union{Nothing, Float64})::Float64) = x === nothing ? throw(ArgumentError("empty")) : x
# a mean by position, in the shape the engine takes
function q5(v::Indexable{T})::T where {T <: FloatLike}
    n = length(v)
    n == 0 && throw(ArgumentError("empty"))
    k = firstindex(v)
    s = v[k]
    for i in k+1:k+n-1
        s = s + v[i]
    end
    return s / oftype(s, n)
end
# a mean by iteration, with a flag in place of a union
function q6(itr::Iterable{T}, z::T)::T where {T <: FloatLike}
    s = z; n = 0
    for x in itr
        s = s + x
        n += 1
    end
    return s / oftype(s, n)
end
function q7(itr::Iterable{T})::T where {T <: FloatLike}
    v = T[]
    for x in itr
        push!(v, x)
    end
    return q5(v)
end
(q8(x::T, y::T)::T) where {T <: FloatLike} = x / oftype(x, 2) + y / oftype(y, 2)
(q9(v::Vector{T})::T) where {T <: FloatLike} = v[1]
(q10(v::AbstractVector{T})::T) where {T <: FloatLike} = v[1]
(q11(x::Float64)::Float64) = x / 1
(q12(v::Vector{T})::Int) where {T <: FloatLike} = length(v)
end
