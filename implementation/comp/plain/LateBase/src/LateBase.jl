"A later ordinary package that knows none of the others: a type of its own, with methods for the functions of Base that the five packages call or assume.
Written as such packages are, with the wide second arguments they have. No piracy: every method names `Money`."
module LateBase

export Money

struct Money
    cents::Int
end
Money(x::Real) = Money(round(Int, 100x))
for f in (:+, :-, :max, :min, :hypot)
    @eval Base.$f(a::Money, b::Money) = Money($f(a.cents, b.cents) isa Int ? $f(a.cents, b.cents) : round(Int, $f(a.cents, b.cents)))
end
for f in (:abs, :sign, :zero, :one, :exp, :log, :sin, :cos, :tanh, :sqrt, :inv, :abs2, :-, :+)
    @eval Base.$f(a::Money) = Money($f(a.cents / 100))
end
for f in (:isnan, :isfinite, :iszero)
    @eval Base.$f(a::Money) = $f(a.cents)
end
Base.zero(::Type{Money}) = Money(0)
Base.one(::Type{Money}) = Money(100)
Base.oneunit(::Type{Money}) = Money(100)
Base.eps(::Type{Money}) = Money(1)
Base.typemax(::Type{Money}) = Money(typemax(Int))
Base.log10(a::Money) = log10(a.cents / 100)
Base.floor(::Type{T}, a::Money) where {T<:Integer} = floor(T, a.cents / 100)
Base.round(::Type{T}, a::Money, r::RoundingMode) where {T<:Integer} = round(T, a.cents / 100, r)
Base.round(a::Money, r::RoundingMode; digits = nothing, sigdigits = nothing, base = nothing) = a
Base.:*(a::Money, x::Real) = Money(a.cents / 100 * x)
Base.:*(x::Real, a::Money) = a * x
Base.:/(a::Money, x::Real) = Money(a.cents / 100 / x)
Base.:/(a::Money, b::Money) = a.cents / b.cents
Base.:^(a::Money, n::Integer) = Money((a.cents / 100)^n)
Base.:(==)(a::Money, b::Money) = a.cents == b.cents
Base.:(==)(a::Money, b::Real) = a.cents == 100b
Base.:(==)(a::Real, b::Money) = b == a
Base.:<(a::Money, b::Money) = a.cents < b.cents
Base.:<=(a::Money, b::Money) = a.cents <= b.cents
Base.isless(a::Money, b::Money) = isless(a.cents, b.cents)
Base.isequal(a::Money, b::Money) = a.cents == b.cents
Base.hash(a::Money, h::UInt) = hash(a.cents, hash(:Money, h))
Base.convert(::Type{Money}, x::Real) = Money(x)
Base.convert(::Type{Float64}, a::Money) = a.cents / 100
Base.convert(::Type{String}, a::Money) = string(a)
Base.oftype(::Money, x::Real) = Money(x)
Base.Float64(a::Money) = a.cents / 100
Base.promote_rule(::Type{Money}, ::Type{<:Real}) = Money
Base.show(io::IO, a::Money) = print(io, a.cents ÷ 100, ".", lpad(a.cents % 100, 2, '0'))
Base.print(io::IO, a::Money) = show(io, a)
Base.show(io::IO, ::MIME"text/plain", a::Money) = print(io, "Money ", a)
Base.string(a::Money) = sprint(print, a)
Base.tryparse(::Type{Money}, s::AbstractString) = (x = tryparse(Float64, s); x === nothing ? nothing : Money(x))
Base.parse(::Type{Money}, s::AbstractString) = Money(parse(Float64, s))
Base.length(::Money) = 1
Base.iterate(a::Money) = (a, nothing)
Base.iterate(::Money, ::Nothing) = nothing
Base.eltype(::Type{Money}) = Money
Base.broadcastable(a::Money) = Ref(a)

"Coins, a vector of money."
struct Coins <: AbstractVector{Money}
    cents::Vector{Int}
end
Base.size(c::Coins) = size(c.cents)
Base.getindex(c::Coins, i::Int) = Money(c.cents[i])
Base.setindex!(c::Coins, x, i::Int) = (c.cents[i] = convert(Money, x).cents; c)
Base.IndexStyle(::Type{Coins}) = IndexLinear()
Base.similar(c::Coins, ::Type{Money}, n::Dims{1}) = Coins(zeros(Int, n))
Base.push!(c::Coins, x::Money) = (push!(c.cents, x.cents); c)
Base.insert!(c::Coins, i::Integer, x::Money) = (insert!(c.cents, i, x.cents); c)
Base.sortperm(c::Coins; kws...) = sortperm(c.cents; kws...)
Base.sort(c::Coins; kws...) = Coins(sort(c.cents; kws...))
Base.sum(c::Coins) = Money(sum(c.cents))
Base.any(f::Function, c::Coins) = any(x -> f(Money(x)), c.cents)
Base.join(io::IO, c::Coins, delim) = join(io, [string(x) for x in c], delim)
Base.collect(c::Coins) = [Money(x) for x in c.cents]
Base.map(f, c::Coins) = [f(x) for x in c]

"A price list."
struct Prices <: AbstractDict{String,Money}
    d::Dict{String,Money}
end
Base.length(p::Prices) = length(p.d)
Base.iterate(p::Prices, s...) = iterate(p.d, s...)
Base.get(p::Prices, k, default) = get(p.d, k, default)
Base.getindex(p::Prices, k) = p.d[k]
Base.setindex!(p::Prices, v, k) = (p.d[k] = v; p)
Base.haskey(p::Prices, k) = haskey(p.d, k)
Base.keys(p::Prices) = keys(p.d)
Base.values(p::Prices) = values(p.d)
Base.get!(f::Function, p::Prices, k) = get!(f, p.d, k)

end
