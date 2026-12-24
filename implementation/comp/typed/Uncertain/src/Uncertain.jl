"""
Numbers with an uncertainty, propagated to first order for independent errors.

    2.0 ± 0.1 + 1.0 ± 0.1
"""
module Uncertain

using TraitWorld
@warn_not_fully_typed @trait_module

export Measurement, ±, value, uncertainty, relative, compatible, weightedmean

"""
    Measurement(val, err)
    val ± err

A value and its standard uncertainty.
"""
struct Measurement{T<:AbstractFloat} <: Real
    val::T
    err::T
    function Measurement{T}(val, err) where {T<:AbstractFloat}
        err < 0 && throw(DomainError(err, "an uncertainty cannot be negative"))
        return new{T}(val, err)
    end
end
Measurement(val::T, err::T) where {T<:AbstractFloat} = Measurement{T}(val, err)
Measurement(val::Real, err::Real) = Measurement(promote(float(val), float(err))...)
Measurement(val::Real) = Measurement(val, zero(val))
Measurement{T}(x::Real) where {T<:AbstractFloat} = Measurement{T}(x, zero(T))
Measurement{T}(x::Measurement) where {T<:AbstractFloat} = Measurement{T}(x.val, x.err)
const ± = Measurement

value(x::Measurement) = x.val
value(x::Real) = x
uncertainty(x::Measurement) = x.err
uncertainty(x::Real) = zero(x)

"The uncertainty as a fraction of the value."
relative(x::Measurement) = abs(x.err / x.val)

# conversion and promotion

Base.promote_rule(::Type{Measurement{T}}, ::Type{Measurement{S}}) where {T,S} = Measurement{promote_type(T, S)}
Base.promote_rule(::Type{Measurement{T}}, ::Type{S}) where {T,S<:Real} = Measurement{promote_type(T, S)}
Base.float(x::Measurement) = x
Base.AbstractFloat(x::Measurement) = x

# arithmetic

Base.:+(a::Measurement, b::Measurement) = Measurement(a.val + b.val, hypot(a.err, b.err))
Base.:-(a::Measurement, b::Measurement) = Measurement(a.val - b.val, hypot(a.err, b.err))
Base.:-(a::Measurement) = Measurement(-a.val, a.err)
function Base.:*(a::Measurement, b::Measurement)
    return Measurement(a.val * b.val, hypot(a.err * b.val, a.val * b.err))
end
function Base.:/(a::Measurement, b::Measurement)
    q = a.val / b.val
    return Measurement(q, hypot(a.err, q * b.err) / abs(b.val))
end
Base.inv(a::Measurement) = one(a) / a
function Base.:^(a::Measurement, n::Integer)
    n == 0 && return one(a)
    return Measurement(a.val^n, abs(n * a.val^(n - 1)) * a.err)
end

Base.abs(a::Measurement) = Measurement(abs(a.val), a.err)
Base.abs2(a::Measurement) = a^2
Base.zero(::Type{Measurement{T}}) where {T} = Measurement(zero(T), zero(T))
Base.one(::Type{Measurement{T}}) where {T} = Measurement(one(T), zero(T))
Base.zero(a::Measurement) = zero(typeof(a))
Base.one(a::Measurement) = one(typeof(a))
Base.eps(::Type{Measurement{T}}) where {T} = Measurement(eps(T))
Base.eps(a::Measurement) = Measurement(eps(a.val))
Base.typemax(::Type{Measurement{T}}) where {T} = Measurement(typemax(T))

function Base.sqrt(a::Measurement)
    r = sqrt(a.val)
    return Measurement(r, iszero(a.err) ? a.err : a.err / 2r)
end
# the rest by their derivatives
for (f, df) in ((:exp, :(exp(v))), (:log, :(inv(v))), (:sin, :(cos(v))), (:cos, :(-sin(v))), (:tanh, :(1 - tanh(v)^2)))
    @eval function Base.$f(a::Measurement)
        v = a.val
        return Measurement($f(v), abs($df) * a.err)
    end
end

# comparison: equal in both parts, ordered by the value (`isless` breaks a tie by the uncertainty)

Base.:(==)(a::Measurement, b::Measurement) = a.val == b.val && a.err == b.err
Base.:<(a::Measurement, b::Measurement) = a.val < b.val
Base.:<=(a::Measurement, b::Measurement) = a.val <= b.val
Base.isequal(a::Measurement, b::Measurement) = isequal(a.val, b.val) && isequal(a.err, b.err)
Base.isless(a::Measurement, b::Measurement) = isless((a.val, a.err), (b.val, b.err))
Base.hash(a::Measurement, h::UInt) = hash(a.err, hash(a.val, h))
Base.isnan(a::Measurement) = isnan(a.val) || isnan(a.err)
Base.isfinite(a::Measurement) = isfinite(a.val) && isfinite(a.err)

"Whether two measurements agree within `sigmas` standard uncertainties of their difference."
function compatible(a::Measurement, b::Measurement; sigmas = 2)
    d = a - b
    return abs(d.val) <= sigmas * d.err
end
compatible(a::Measurement, b::Real; kws...) = compatible(a, Measurement(b); kws...)

"""
    weightedmean(xs)

The mean of measurements of one quantity, each weighted by the inverse square of its uncertainty.
"""
function weightedmean(xs)
    isempty(xs) && throw(ArgumentError("the weighted mean of nothing"))
    any(x -> iszero(uncertainty(x)), xs) && throw(DomainError(xs, "a measurement without uncertainty has no weight"))
    w = sum(x -> inv(abs2(uncertainty(x))), xs)
    m = sum(x -> value(x) / abs2(uncertainty(x)), xs)
    return Measurement(m / w, inv(sqrt(w)))
end

# text

"The digits after the point that show `err` to two significant ones."
function shown_digits(err)
    return 1 - floor(Int, log10(err))
end

function Base.show(io::IO, a::Measurement)
    if iszero(a.err) || !isfinite(a)
        print(io, a.val, " ± ", a.err)
    else
        digits = max(shown_digits(a.err), 0)
        print(io, round(a.val; digits), " ± ", round(a.err; digits))
    end
end

function Base.tryparse(::Type{Measurement{T}}, s::AbstractString) where {T<:AbstractFloat}
    parts = split(s, '±')
    length(parts) in (1, 2) || return nothing
    val = tryparse(T, strip(parts[1]))
    val === nothing && return nothing
    length(parts) == 1 && return Measurement(val)
    err = tryparse(T, strip(parts[2]))
    (err === nothing || err < 0) && return nothing
    return Measurement(val, err)
end
function Base.parse(::Type{Measurement{T}}, s::AbstractString) where {T<:AbstractFloat}
    x = tryparse(Measurement{T}, s)
    x === nothing && throw(ArgumentError("no measurement: $(repr(s))"))
    return x
end
Base.parse(::Type{Measurement}, s::AbstractString) = parse(Measurement{Float64}, s)

# compiled into the package's image
if ccall(:jl_generating_output, Cint, ()) == 1
    let a = 2.0 ± 0.1, b = parse(Measurement, "1.5 ± 0.2")
        string(sqrt(a * b + a / b - 1)); sort([a, b]); weightedmean([a, b]); compatible(a, b)
    end
end

end
