# (chk1, E-958: ../../first/stats with its genuine faults repaired and nothing else: `FloatLike` states no `x / n` with an integer `n`,
#  no `oftype(x, NaN)`: `over`, `half` and `nan` below)
# E-946: the trait layer of Statistics' core at real numbers (rule 20's `TraitPkg`)
module TraitStatistics
using TraitWorld
@warn_not_fully_typed @trait_module surface = Main.Tier
export Datum, asfloat, mean, var, varm, std, stdm, middle, median, median!

"A real number, with the floating-point type its means have."
@trait Datum{F <: FloatLike} <: Comparable begin
    asfloat(x::Datum{F})::F
end
for T in (Int8, Int16, Int32, Int64, Int128, UInt8, UInt16, UInt32, UInt64, UInt128)
    @eval @implement Datum{Float64} $T begin asfloat(x) = Float64(x) end
end
for T in (Float16, Float32, Float64)
    @eval @implement Datum{$T} $T begin asfloat(x) = x end
end

"`total / n`, `n` a count."
over(total::F, n::Int) where {F <: FloatLike} = total / oftype(total, n)
nan(::Type{F}) where {F <: FloatLike} = oftype(zero(F), NaN)
half(x::F) where {F <: FloatLike} = x / oftype(x, 2)

# mean
function mean(itr::Iterable{T})::F where {F <: FloatLike, T <: Datum{F}}
    count = 0
    total = zero(F)
    for x in itr
        total += asfloat(x)
        count += 1
    end
    return over(total, count)
end
function mean(f::Callable{Tuple{X}, T}, itr::Iterable{X})::F where {X, F <: FloatLike, T <: Datum{F}}
    count = 0
    total = zero(F)
    for x in itr
        total += asfloat(f(x))
        count += 1
    end
    return over(total, count)
end
function mean(A::Vector{T})::F where {F <: FloatLike, T <: Datum{F}}
    isempty(A) && return nan(F)
    return over(sum(asfloat, A), length(A))
end
function mean(f::Callable{Tuple{X}, T}, A::Vector{X})::F where {X, F <: FloatLike, T <: Datum{F}}
    isempty(A) && return nan(F)
    return over(sum(x -> asfloat(f(x)), A), length(A))
end
function mean(r::AbstractRange{T})::F where {F <: FloatLike, T <: Datum{F}}
    (@assume isempty(r)::Bool) && return nan(F)
    return half(asfloat(@assume first(r)::T)) + half(asfloat(@assume last(r)::T))
end

# var & std
"Welford's algorithm: one pass, and the mean comes with it."
function var(itr::Iterable{T}; corrected::Bool = true)::F where {F <: FloatLike, T <: Datum{F}}
    count = 0
    M = zero(F)
    S = zero(F)
    for x in itr
        value = asfloat(x)
        count += 1
        new_M = M + over(value - M, count)
        S = S + (value - M) * (value - new_M)
        M = new_M
    end
    count == 0 && return nan(F)
    return over(S, count - Int(corrected))
end
function varm(itr::Iterable{T}, m::F; corrected::Bool = true)::F where {F <: FloatLike, T <: Datum{F}}
    count = 0
    sum2 = zero(F)
    for x in itr
        sum2 += abs2(asfloat(x) - m)
        count += 1
    end
    count == 0 && return nan(F)
    return over(sum2, count - Int(corrected))
end
function varm(A::Vector{T}, m::F; corrected::Bool = true)::F where {F <: FloatLike, T <: Datum{F}}
    n = length(A)
    n == 0 && return nan(F)
    return over(mapreduce(x -> abs2(asfloat(x) - m), +, A), n - Int(corrected))
end
var(A::Vector{T}; corrected::Bool = true) where {F <: FloatLike, T <: Datum{F}} = varm(A, mean(A); corrected)
function varm(v::AbstractRange{T}, m::F)::F where {F <: FloatLike, T <: Datum{F}}
    f = asfloat(@assume first(v)::T) - m
    s = asfloat(@assume step(v)::T)
    l = @assume length(v)::Int
    (l == 0 || l == 1) && return nan(F)
    return f^2 * l / (l - 1) + f * s * l + s^2 * l * (2 * l - 1) / 6
end
function var(v::AbstractRange{T})::F where {F <: FloatLike, T <: Datum{F}}
    s = asfloat(@assume step(v)::T)
    l = @assume length(v)::Int
    (l == 0 || l == 1) && return nan(F)
    return abs2(s) * (l + 1) * l / 12
end
std(A::Vector{T}; corrected::Bool = true) where {F <: FloatLike, T <: Datum{F}} = sqrt(var(A; corrected))
std(itr::Iterable{T}; corrected::Bool = true) where {F <: FloatLike, T <: Datum{F}} = sqrt(var(itr; corrected))
stdm(itr::Iterable{T}, m::F; corrected::Bool = true) where {F <: FloatLike, T <: Datum{F}} = sqrt(varm(itr, m; corrected))

# median & middle
middle(x::Datum{F}) where {F <: FloatLike} = asfloat(x)
middle(x::T, y::T) where {F <: FloatLike, T <: Datum{F}} = half(asfloat(x)) + half(asfloat(y))
middle(a::Vector{T}) where {F <: FloatLike, T <: Datum{F}} = ((v1, v2) = @assume extrema(a)::Tuple{T, T}; middle(v1, v2))
function middle(a::AbstractRange{T})::F where {F <: FloatLike, T <: Datum{F}}
    (@assume isempty(a)::Bool) && throw(ArgumentError("middle of an empty range is undefined."))
    return middle((@assume first(a)::T), (@assume last(a)::T))
end
function median!(v::Vector{T})::F where {F <: FloatLike, T <: Datum{F}}
    isempty(v) && throw(ArgumentError("median of an empty array is undefined, $(repr(v))"))
    nanix = findfirst(x -> isnan(asfloat(x)), v)
    isnothing(nanix) || return asfloat(v[nanix])
    n = length(v)
    mid = div(1 + n, 2)
    if isodd(n)
        return middle(partialsort!(v, mid))
    else
        m = partialsort!(v, mid:mid+1)
        return middle(m[1], m[2])
    end
end
median(itr::Iterable{T}) where {F <: FloatLike, T <: Datum{F}} = median!(@assume collect(itr)::Vector{T})
median(v::Vector{T}) where {F <: FloatLike, T <: Datum{F}} = median!(copy(v))
median(r::AbstractRange{T}) where {F <: FloatLike, T <: Datum{F}} = mean(r)
median(f::Callable{Tuple{X}, T}, v::Vector{X}) where {X, F <: FloatLike, T <: Datum{F}} = median!(@assume map(f, v)::Vector{T})
end
