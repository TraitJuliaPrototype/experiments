# E-946: the trait layer of Statistics' core at real numbers (rule 20's `TraitPkg`)
# (the trait in a package of its own: in the module that declares it, a call at a box is read through every member)
module TraitDatum
using TraitWorld
@warn_not_fully_typed @trait_module surface = Main.Tier
export Datum, asfloat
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
end

module TraitStatistics
using TraitWorld
import ..TraitDatum: Datum, asfloat
@warn_not_fully_typed @trait_module surface = Main.Tier
export Datum, asfloat, mean, var, varm, std, stdm, middle, median, median!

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
# (`f` returns the floating-point type itself: the result of a `Callable{A, T}` with `T <: Datum{F}` is known as a `Datum{F}` only)
function mean(f::Callable{Tuple{X}, F}, itr::Iterable{X})::F where {X, F <: FloatLike}
    count = 0
    total = zero(F)
    for x in itr
        total += f(x)
        count += 1
    end
    return over(total, count)
end
function mean(A::Vector{T})::F where {F <: FloatLike, T <: Datum{F}}
    isempty(A) && return nan(F)
    # (not `sum(asfloat, A)`: `sum` would be given a function of this package's; not a loop: `sum` adds pairwise, which the tests ask for)
    xs = F[]
    for x in A
        push!(xs, asfloat(x))
    end
    return over(sum(xs), length(A))
end
function mean(f::Callable{Tuple{X}, F}, A::Vector{X})::F where {X, F <: FloatLike}
    isempty(A) && return nan(F)
    xs = F[]
    for x in A
        push!(xs, f(x))
    end
    return over(sum(xs), length(A))
end
function mean(r::AbstractRange{T})::F where {F <: FloatLike, T <: Datum{F}}
    isempty(r) && return nan(F)
    return half(asfloat(first(r))) + half(asfloat(last(r)))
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
# (`corrected` by position: the call of the keyword's method finds none where `T <: Datum{F}` and `m::F` share `F`)
function varm(itr::Iterable{T}, m::F, corrected::Bool)::F where {F <: FloatLike, T <: Datum{F}}
    count = 0
    sum2 = zero(F)
    for x in itr
        sum2 += abs2(asfloat(x) - m)
        count += 1
    end
    count == 0 && return nan(F)
    return over(sum2, count - Int(corrected))
end
function varm(A::Vector{T}, m::F, corrected::Bool)::F where {F <: FloatLike, T <: Datum{F}}
    n = length(A)
    n == 0 && return nan(F)
    xs = F[]
    for x in A
        push!(xs, abs2(asfloat(x) - m))
    end
    return over(sum(xs), n - Int(corrected))
end
var(A::Vector{T}; corrected::Bool = true) where {F <: FloatLike, T <: Datum{F}} = varm(A, mean(A), corrected)
# (boxed: the result of `length` at a range, some integer, is read as each of eleven types, and `Int` of it left to dispatch)
count(v::AbstractRange) = Int(Dynamic{IntegerLike}(length(v)))
"The step of a range of `l > 1` numbers. (`step(v)` need not be a `T`.)"
gap(v::AbstractRange{T}, l::Int) where {F <: FloatLike, T <: Datum{F}} = over(asfloat(last(v)) - asfloat(first(v)), l - 1)
function varm(v::AbstractRange{T}, m::F)::F where {F <: FloatLike, T <: Datum{F}}
    l = count(v)
    (l == 0 || l == 1) && return nan(F)
    f = asfloat(first(v)) - m
    s = gap(v, l)
    n = oftype(m, l)
    return over(abs2(f) * n, l - 1) + f * s * n + over(abs2(s) * n * oftype(m, 2 * l - 1), 6)
end
function var(v::AbstractRange{T})::F where {F <: FloatLike, T <: Datum{F}}
    l = count(v)
    (l == 0 || l == 1) && return nan(F)
    s = gap(v, l)
    return over(abs2(s) * oftype(s, l + 1) * oftype(s, l), 12)
end
std(A::Vector{T}; corrected::Bool = true) where {F <: FloatLike, T <: Datum{F}} = sqrt(var(A; corrected))
std(itr::Iterable{T}; corrected::Bool = true) where {F <: FloatLike, T <: Datum{F}} = sqrt(var(itr; corrected))
function stdm(itr::Iterable{T}, m::F, corrected::Bool) where {F <: FloatLike, T <: Datum{F}}
    # (`varm`'s body: a call of `varm(itr, m, corrected)` finds no method where `T <: Datum{F}` and `m::F` share `F`)
    count = 0
    sum2 = zero(F)
    for x in itr
        sum2 += abs2(asfloat(x) - m)
        count += 1
    end
    count == 0 && return nan(F)
    return sqrt(over(sum2, count - Int(corrected)))
end

# median & middle
middle(x::Datum{F}) where {F <: FloatLike} = asfloat(x)
middle(x::T, y::T) where {F <: FloatLike, T <: Datum{F}} = half(asfloat(x)) + half(asfloat(y))
middle(a::Vector{T}) where {F <: FloatLike, T <: Datum{F}} = middle(minimum(a), maximum(a))
function middle(a::AbstractRange{T})::F where {F <: FloatLike, T <: Datum{F}}
    isempty(a) && throw(ArgumentError("middle of an empty range is undefined."))
    return middle(first(a), last(a))
end
function median!(v::Vector{T})::F where {F <: FloatLike, T <: Datum{F}}
    isempty(v) && throw(ArgumentError("median of an empty array is undefined, $(repr(v))"))
    for x in v
        isnan(asfloat(x)) && return asfloat(x)
    end
    n = length(v)
    mid = div(1 + n, 2)
    if isodd(n)
        return asfloat(partialsort!(v, mid))
    else
        a = partialsort!(v, mid)
        return middle(a, partialsort!(v, mid + 1))
    end
end
function median(itr::Iterable{T}) where {F <: FloatLike, T <: Datum{F}}
    v = T[]
    for x in itr
        push!(v, x)
    end
    return median!(v)
end
median(v::Vector{T}) where {F <: FloatLike, T <: Datum{F}} = median!(copy(v))
median(r::AbstractRange{T}) where {F <: FloatLike, T <: Datum{F}} = mean(r)
function median(f::Callable{Tuple{X}, T}, v::Vector{X}) where {X, F <: FloatLike, T <: Datum{F}}
    ys = T[]
    for x in v
        push!(ys, f(x))
    end
    return median!(ys)
end
end
