# small readings that decide between the classes (a), (d) and (e): each function one question
module Statistics
using TraitWorld; @warn_not_fully_typed @trait_module
export p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15
# the idiom of Base's documentation of `iterate`, the state in a variable assigned again
function p1(itr::Iterable{T})::T where {T <: FloatLike}
    y = iterate(itr)
    y === nothing && throw(ArgumentError("empty"))
    total, state = y
    y = iterate(itr, state)
    while y !== nothing
        value, state = y
        total += value
        y = iterate(itr, state)
    end
    return total
end
# the same without destructuring
function p2(itr::Iterable{T})::T where {T <: FloatLike}
    y = iterate(itr)
    y === nothing && throw(ArgumentError("empty"))
    return y[1]
end
# one destructuring, no loop
function p3(itr::Iterable{T})::T where {T <: FloatLike}
    y = iterate(itr)
    y === nothing && throw(ArgumentError("empty"))
    value, state = y
    return value
end
# a mean in the shape the engine takes: a `for`, a count, a division by the count made a T
function p4(itr::Iterable{T})::T where {T <: FloatLike}
    s = nothing; n = 0
    for x in itr
        s = s === nothing ? x : s + x
        n += 1
    end
    s === nothing && throw(ArgumentError("empty"))
    return s / oftype(s, n)
end
p5(x::T) where {T <: FloatLike} = x / 1
(p6(x::T)::T) where {T <: FloatLike} = x / oftype(x, 1)
p7(x::Union{Bool,Int8,Int16,Int32,Int64})::Float64 = Float64(x)
p8(x::Union{Bool,Int8,Int16})::Float64 = Float64(x)
function p9(v::Vector{T})::T where {T <: FloatLike}
    s = v[1]
    for i in 2:length(v)
        s = s + v[i]
    end
    return s / oftype(s, length(v))
end
(p10(f::Callable{Tuple{T}, T}, x::T)::T) where {T <: FloatLike} = f(x)
(p11(x::T)::T) where {T <: FloatLike} = p10(identity, x)
(p12(x::T)::T) where {T <: FloatLike} = p10(abs, x)
(p13(v::Vector{T})::T) where {T <: FloatLike} = v[1]
function p14(v::Vector{T})::Vector{T} where {T <: FloatLike}
    sort!(v)
    return v
end
(p15(v::Vector{T})::Bool) where {T} = eltype(v) >: Missing && any(ismissing, v)
end
