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
struct Measurement{T<:Elementary} <: Real
    val::T
    err::T
    function Measurement{T}(val::T, err::T) where {T<:Elementary}
        err < 0 && throw(DomainError(err, "an uncertainty cannot be negative"))
        return new{T}(val, err)
    end
end
Measurement(val::T, err::T) where {T<:Elementary} = Measurement{T}(val, err)
Measurement(val::Int, err::T) where {T<:Elementary} = Measurement{T}(oftype(err, val), err)
Measurement(val::T, err::Int) where {T<:Elementary} = Measurement{T}(val, oftype(val, err))
Measurement(val::Int, err::Int) = Measurement{Float64}(Float64(val), Float64(err))
Measurement(val::T) where {T<:Elementary} = Measurement{T}(val, zero(T))
Measurement{T}(x::Int) where {T<:Elementary} = Measurement{T}(oftype(zero(T), x), zero(T))
Measurement{T}(x::Float64) where {T<:Elementary} = Measurement{T}(oftype(zero(T), x), zero(T))
Measurement{T}(x::Measurement{T}) where {T<:Elementary} = x
Measurement(x::Measurement{T}) where {T<:Elementary} = x
const ± = Measurement

(value(x::Measurement{T})::T) where {T<:Elementary} = x.val
value(x::Real) = x
(uncertainty(x::Measurement{T})::T) where {T<:Elementary} = x.err
uncertainty(x::T) where {T<:Arithmetic} = zero(x)

"The uncertainty as a fraction of the value."
(relative(x::Measurement{T})::T) where {T<:Elementary} = abs(x.err / x.val)

# conversion and promotion

Base.promote_rule(::Type{Measurement{T}}, ::Type{T}) where {T<:Elementary} = Measurement{T}
Base.promote_rule(::Type{Measurement{T}}, ::Type{Int}) where {T<:Elementary} = Measurement{T}
Base.float(x::Measurement) = x
Base.AbstractFloat(x::Measurement) = x

# arithmetic

Base.:+(a::Measurement{T}, b::Measurement{T}) where {T<:Elementary} = Measurement(a.val + b.val, hypot(a.err, b.err))
Base.:-(a::Measurement{T}, b::Measurement{T}) where {T<:Elementary} = Measurement(a.val - b.val, hypot(a.err, b.err))
Base.:-(a::Measurement{T}) where {T<:Elementary} = Measurement(-a.val, a.err)
function Base.:*(a::Measurement{T}, b::Measurement{T}) where {T<:Elementary}
    return Measurement(a.val * b.val, hypot(a.err * b.val, a.val * b.err))
end
function Base.:/(a::Measurement{T}, b::Measurement{T}) where {T<:Elementary}
    q = a.val / b.val
    return Measurement(q, hypot(a.err, q * b.err) / abs(b.val))
end
(Base.inv(a::Measurement{T})::Measurement{T}) where {T<:Elementary} = one(a) / a
function Base.:^(a::Measurement{T}, n::Int)::Measurement{T} where {T<:Elementary}
    n == 0 && return one(a)
    return Measurement(a.val^n, abs(n * a.val^(n - 1)) * a.err)
end

Base.abs(a::Measurement{T}) where {T<:Elementary} = Measurement(abs(a.val), a.err)
Base.abs2(a::Measurement{T}) where {T<:Elementary} = a^2
Base.zero(::Type{Measurement{T}}) where {T<:Elementary} = Measurement(zero(T), zero(T))
Base.one(::Type{Measurement{T}}) where {T<:Elementary} = Measurement(one(T), zero(T))
(Base.zero(a::Measurement{T})::Measurement{T}) where {T<:Elementary} = zero(typeof(a))
(Base.one(a::Measurement{T})::Measurement{T}) where {T<:Elementary} = one(typeof(a))
Base.eps(::Type{Measurement{T}}) where {T<:Elementary} = Measurement{T}(eps(T), zero(T))        # F: Measurement(eps(T))
Base.eps(a::Measurement{T}) where {T<:Elementary} = Measurement{T}(eps(a.val), zero(T))
Base.typemax(::Type{Measurement{T}}) where {T<:Elementary} = Measurement{T}(typemax(T), zero(T))        # F: Measurement(typemax(T))

function Base.sqrt(a::Measurement{T}) where {T<:Elementary}
    r = sqrt(a.val)
    return Measurement(r, iszero(a.err) ? a.err : a.err / 2r)
end
# the rest by their derivatives
for (f, df) in ((:exp, :(exp(v))), (:log, :(inv(v))), (:sin, :(cos(v))), (:cos, :(-sin(v))), (:tanh, :(1 - tanh(v)^2)))
    @eval function Base.$f(a::Measurement{T}) where {T<:Elementary}
        v = a.val
        return Measurement($f(v), abs($df) * a.err)
    end
end

# comparison: equal in both parts, ordered by the value (`isless` breaks a tie by the uncertainty)

Base.:(==)(a::Measurement{T}, b::Measurement{T}) where {T<:Elementary} = a.val == b.val && a.err == b.err
Base.:<(a::Measurement{T}, b::Measurement{T}) where {T<:Elementary} = a.val < b.val
Base.:<=(a::Measurement{T}, b::Measurement{T}) where {T<:Elementary} = a.val <= b.val
Base.isequal(a::Measurement{T}, b::Measurement{T}) where {T<:Elementary} = isequal(a.val, b.val) && isequal(a.err, b.err)
Base.isless(a::Measurement{T}, b::Measurement{T}) where {T<:Elementary} = isless((a.val, a.err), (b.val, b.err))
Base.hash(a::Measurement, h::UInt) = hash(a.err, hash(a.val, h))
Base.isnan(a::Measurement{T}) where {T<:Elementary} = isnan(a.val) || isnan(a.err)
Base.isfinite(a::Measurement{T}) where {T<:Elementary} = isfinite(a.val) && isfinite(a.err)

@implement FloatLike Measurement{T} where {T<:Elementary}

"Whether two measurements agree within `sigmas` standard uncertainties of their difference."
function compatible(a::Measurement{T}, b::Measurement{T}; sigmas::Union{Int,Float64} = 2) where {T<:Elementary}
    d = a - b
    return abs(d.val) <= oftype(d.err, sigmas) * d.err        # F: sigmas * d.err
end
compatible(a::Measurement{T}, b::T; sigmas::Union{Int,Float64} = 2) where {T<:Elementary} = compatible(a, Measurement{T}(b, zero(T)); sigmas)

"""
    weightedmean(xs)

The mean of measurements of one quantity, each weighted by the inverse square of its uncertainty.
"""
function weightedmean(xs::Reiterable{Measurement{T}}) where {T<:Elementary}
    isempty(xs) && throw(ArgumentError("the weighted mean of nothing"))
    (@assume any(x -> iszero(uncertainty(x)), xs)::Bool) && throw(DomainError(xs, "a measurement without uncertainty has no weight"))
    # F: w = sum(x -> inv(abs2(uncertainty(x))), xs)
    #    m = sum(x -> value(x) / abs2(uncertainty(x)), xs)
    w = m = zero(T)
    for x in xs
        w += inv(abs2(uncertainty(x)))
        m += value(x) / abs2(uncertainty(x))
    end
    return Measurement(m / w, inv(sqrt(w)))
end

# text

"The digits after the point that show `err` to two significant ones."
function shown_digits(err::T)::Int where {T<:Elementary}
    return 1 - @assume floor(Int, log10(err))::Int
end

function Base.show(io::IO, a::Measurement{T}) where {T<:Elementary}
    if iszero(a.err) || !isfinite(a)
        print(io, a.val, " ± ", a.err)
    else
        digits = max(shown_digits(a.err), 0)
        print(io, (@assume round(a.val; digits)::T), " ± ", (@assume round(a.err; digits)::T))
    end
end

function Base.tryparse(::Type{Measurement{T}}, s::AbstractString)::Union{Nothing,Measurement{T}} where {T<:Elementary}
    parts = split(String(s), '±')
    length(parts) in (1, 2) || return nothing
    val = @assume tryparse(T, strip(parts[1]))::Union{Nothing,T}
    val === nothing && return nothing
    length(parts) == 1 && return Measurement{T}(val, zero(T))        # F: Measurement(val)
    err = @assume tryparse(T, strip(parts[2]))::Union{Nothing,T}
    (err === nothing || err < 0) && return nothing
    return Measurement(val, err)
end
function Base.parse(::Type{Measurement{T}}, s::AbstractString)::Measurement{T} where {T<:Elementary}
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
