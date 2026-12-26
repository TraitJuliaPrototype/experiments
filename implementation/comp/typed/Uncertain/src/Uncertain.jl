"""
Numbers with an uncertainty, propagated to first order for independent errors.

    2.0 ± 0.1 + 1.0 ± 0.1
"""
module Uncertain

using TraitWorld
@enforce_fully_typed @trait_module

export Measurement, ±, value, uncertainty, relative, compatible, weightedmean

"""
    Measurement(val, err)
    val ± err

A value and its standard uncertainty.
"""
struct Measurement{T<:FloatLike} <: Real
    val::T
    err::T
    function Measurement{T}(val::T, err::T) where {T<:FloatLike}
        err < zero(T) && throw(DomainError(err, "an uncertainty cannot be negative"))
        return new{T}(val, err)
    end
end
Measurement(val::T, err::T) where {T<:FloatLike} = Measurement{T}(val, err)
Measurement(val::Int, err::T) where {T<:FloatLike} = Measurement{T}(oftype(err, val), err)
Measurement(val::T, err::Int) where {T<:FloatLike} = Measurement{T}(val, oftype(val, err))
Measurement(val::Int, err::Int) = Measurement{Float64}(Float64(val), Float64(err))
Measurement(val::T) where {T<:FloatLike} = Measurement{T}(val, zero(T))
Measurement{T}(x::Int) where {T<:FloatLike} = Measurement{T}(oftype(zero(T), x), zero(T))
Measurement{T}(x::Float64) where {T<:FloatLike} = Measurement{T}(oftype(zero(T), x), zero(T))
Measurement{T}(x::Measurement{T}) where {T<:FloatLike} = x
Measurement(x::Measurement{T}) where {T<:FloatLike} = x
const ± = Measurement

(value(x::Measurement{T})::T) where {T<:FloatLike} = x.val
(uncertainty(x::Measurement{T})::T) where {T<:FloatLike} = x.err
# a number without an uncertainty (a method at `T<:Arithmetic` would promise a `Measurement` for a `Measurement`)
for T in (Bool, Int, Float16, Float32, Float64, BigInt, BigFloat)
    @eval value(x::$T)::$T = x
    @eval uncertainty(x::$T)::$T = zero(x)
end

"The uncertainty as a fraction of the value."
(relative(x::Measurement{T})::T) where {T<:FloatLike} = abs(x.err / x.val)

# conversion and promotion

Base.promote_rule(::Type{Measurement{T}}, ::Type{T}) where {T<:FloatLike} = Measurement{T}
Base.promote_rule(::Type{Measurement{T}}, ::Type{Int}) where {T<:FloatLike} = Measurement{T}
Base.float(x::Measurement) = x
Base.AbstractFloat(x::Measurement) = x

# arithmetic

(quadsum(a::T, b::T)::T) where {T<:FloatLike} = @assume hypot(a, b)::T

Base.:+(a::Measurement{T}, b::Measurement{T}) where {T<:FloatLike} = Measurement(a.val + b.val, quadsum(a.err, b.err))
Base.:-(a::Measurement{T}, b::Measurement{T}) where {T<:FloatLike} = Measurement(a.val - b.val, quadsum(a.err, b.err))
Base.:-(a::Measurement{T}) where {T<:FloatLike} = Measurement((@assume (-a.val)::T), a.err)
function Base.:*(a::Measurement{T}, b::Measurement{T}) where {T<:FloatLike}
    return Measurement(a.val * b.val, quadsum(a.err * b.val, a.val * b.err))
end
function Base.:/(a::Measurement{T}, b::Measurement{T}) where {T<:FloatLike}
    q = a.val / b.val
    return Measurement(q, quadsum(a.err, q * b.err) / abs(b.val))
end
(Base.inv(a::Measurement{T})::Measurement{T}) where {T<:FloatLike} = one(a) / a
function Base.:^(a::Measurement{T}, n::Int)::Measurement{T} where {T<:FloatLike}
    n == 0 && return one(a)
    # F: return Measurement(a.val^n, abs(n * a.val^(n - 1)) * a.err)
    return Measurement(a.val^n, abs(oftype(a.val, n) * a.val^(n - 1)) * a.err)
end

Base.abs(a::Measurement{T}) where {T<:FloatLike} = Measurement(abs(a.val), a.err)
Base.abs2(a::Measurement{T}) where {T<:FloatLike} = a^2
Base.zero(::Type{Measurement{T}}) where {T<:FloatLike} = Measurement(zero(T), zero(T))
Base.one(::Type{Measurement{T}}) where {T<:FloatLike} = Measurement(one(zero(T)), zero(T))        # F: Measurement(one(T), zero(T))
(Base.zero(a::Measurement{T})::Measurement{T}) where {T<:FloatLike} = zero(typeof(a))
(Base.one(a::Measurement{T})::Measurement{T}) where {T<:FloatLike} = one(typeof(a))
Base.eps(::Type{Measurement{T}}) where {T<:FloatLike} = Measurement{T}(eps(one(zero(T))), zero(T))        # F: Measurement(eps(T))
Base.eps(a::Measurement{T}) where {T<:FloatLike} = Measurement{T}(eps(a.val), zero(T))
Base.typemax(::Type{Measurement{T}}) where {T<:FloatLike} = Measurement{T}(typemax(zero(T)), zero(T))        # F: Measurement(typemax(T))

function Base.sqrt(a::Measurement{T}) where {T<:FloatLike}
    r = sqrt(a.val)
    return Measurement(r, a.err == zero(T) ? a.err : a.err / (r + r))        # F: iszero(a.err) ? a.err : a.err / 2r
end
# the rest by their derivatives
# F: (:log, :(inv(v))), (:cos, :(-sin(v))), (:tanh, :(1 - tanh(v)^2))
for (f, df) in ((:exp, :(@assume exp(v)::T)), (:log, :(one(v) / v)), (:sin, :(@assume cos(v)::T)), (:cos, :(@assume sin(v)::T)),
                (:tanh, :(one(v) - abs2(@assume tanh(v)::T))))
    @eval function Base.$f(a::Measurement{T}) where {T<:FloatLike}
        v = a.val
        return Measurement((@assume $f(v)::T), abs($df) * a.err)
    end
end

# comparison: equal in both parts, ordered by the value (`isless` breaks a tie by the uncertainty)

Base.:(==)(a::Measurement{T}, b::Measurement{T}) where {T<:FloatLike} = a.val == b.val && a.err == b.err
Base.:<(a::Measurement{T}, b::Measurement{T}) where {T<:FloatLike} = a.val < b.val
Base.:<=(a::Measurement{T}, b::Measurement{T}) where {T<:FloatLike} = a.val <= b.val
Base.isequal(a::Measurement{T}, b::Measurement{T}) where {T<:FloatLike} = isequal(a.val, b.val) && isequal(a.err, b.err)
Base.isless(a::Measurement{T}, b::Measurement{T}) where {T<:FloatLike} = isless((a.val, a.err), (b.val, b.err))
Base.hash(a::Measurement, h::UInt) = hash(a.err, hash(a.val, h))
Base.isnan(a::Measurement{T}) where {T<:FloatLike} = isnan(a.val) || isnan(a.err)
Base.isfinite(a::Measurement{T}) where {T<:FloatLike} = (@assume isfinite(a.val)::Bool) && (@assume isfinite(a.err)::Bool)

@implement FloatLike Measurement{T} where {T<:FloatLike}

@declare compatible(a::Measurement{T}, b::Measurement{T}; sigmas::Union{Int,Float64})::Bool where {T<:FloatLike}
@declare compatible(a::Measurement{T}, b::T; sigmas::Union{Int,Float64})::Bool where {T<:FloatLike}

"Whether two measurements agree within `sigmas` standard uncertainties of their difference."
function compatible(a::Measurement{T}, b::Measurement{T}; sigmas::Union{Int,Float64} = 2) where {T<:FloatLike}
    d = a - b
    return abs(d.val) <= oftype(d.err, sigmas) * d.err        # F: sigmas * d.err
end
compatible(a::Measurement{T}, b::T; sigmas::Union{Int,Float64} = 2) where {T<:FloatLike} = compatible(a, Measurement{T}(b, zero(T)); sigmas)

"""
    weightedmean(xs)

The mean of measurements of one quantity, each weighted by the inverse square of its uncertainty.
"""
function weightedmean(xs::Reiterable{Measurement{T}})::Measurement{T} where {T<:FloatLike}
    isempty(xs) && throw(ArgumentError("the weighted mean of nothing"))
    (@assume any(x -> uncertainty(x) == zero(T), xs)::Bool) && throw(DomainError(xs, "a measurement without uncertainty has no weight"))
    # F: w = sum(x -> inv(abs2(uncertainty(x))), xs)
    #    m = sum(x -> value(x) / abs2(uncertainty(x)), xs)
    unit = one(zero(T))
    w = m = zero(T)
    for x in xs
        w += unit / abs2(uncertainty(x))
        m += value(x) / abs2(uncertainty(x))
    end
    return Measurement(m / w, unit / sqrt(w))
end

# text

"The digits after the point that show `err` to two significant ones."
function shown_digits(err::T)::Int where {T<:FloatLike}
    return 1 - @assume floor(Int, @assume log10(err)::T)::Int
end

function Base.show(io::IO, a::Measurement{T}) where {T<:FloatLike}
    if a.err == zero(T) || !isfinite(a)        # F: iszero(a.err)
        print(io, a.val, " ± ", a.err)
    else
        digits = max(shown_digits(a.err), 0)
        print(io, (@assume round(a.val; digits)::T), " ± ", (@assume round(a.err; digits)::T))
    end
end

function Base.tryparse(::Type{Measurement{T}}, s::AbstractString)::Union{Nothing,Measurement{T}} where {T<:FloatLike}
    parts = split(String(s), '±')
    length(parts) in (1, 2) || return nothing
    val = @assume tryparse(T, strip(parts[1]))::Union{Nothing,T}
    val === nothing && return nothing
    length(parts) == 1 && return Measurement{T}(val, zero(T))        # F: Measurement(val)
    err = @assume tryparse(T, strip(parts[2]))::Union{Nothing,T}
    (err === nothing || err < zero(T)) && return nothing
    return Measurement(val, err)
end
function Base.parse(::Type{Measurement{T}}, s::AbstractString)::Measurement{T} where {T<:FloatLike}
    x = tryparse(Measurement{T}, s)
    x === nothing && throw(ArgumentError("no measurement: $(repr(s))"))
    return x
end
Base.parse(::Type{Measurement}, s::AbstractString)::Measurement{Float64} = parse(Measurement{Float64}, s)

# compiled into the package's image
if ccall(:jl_generating_output, Cint, ()) == 1
    let a = 2.0 ± 0.1, b = parse(Measurement, "1.5 ± 0.2")
        string(sqrt(a * b + a / b - 1)); sort([a, b]); weightedmean([a, b]); compatible(a, b)
    end
end

end
