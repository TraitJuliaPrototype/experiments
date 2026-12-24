# The number: a fully typed package's, right but for the one method each pair adds
NUM = """
export My
struct My <: Real; raw::Float64; end
My(x::Int) = My(Float64(x))
Base.promote_rule(::Type{My}, ::Type{Float64}) = My
Base.promote_rule(::Type{My}, ::Type{Int}) = My
Base.:+(a::My, b::My) = My(a.raw + b.raw)
Base.:-(a::My, b::My) = My(a.raw - b.raw)
Base.:-(a::My) = My(-a.raw)
Base.:*(a::My, b::My) = My(a.raw * b.raw)
Base.:/(a::My, b::My) = My(a.raw / b.raw)
Base.:<(a::My, b::My) = a.raw < b.raw
Base.:<=(a::My, b::My) = a.raw <= b.raw
Base.isless(a::My, b::My) = isless(a.raw, b.raw)
Base.zero(::Type{My}) = My(0.0)
Base.one(::Type{My}) = My(1.0)
Base.isequal(a::My, b::My) = isequal(a.raw, b.raw)
Base.:(==)(a::My, b::My) = a.raw == b.raw
Base.hash(a::My, h::UInt) = hash(a.raw, h)
Base.abs(a::My) = My(abs(a.raw))
Base.isnan(a::My) = isnan(a.raw)
Base.eps(a::My) = My(eps(a.raw))
Base.typemax(::Type{My}) = My(Inf)
Base.sqrt(a::My) = My(sqrt(a.raw))
@implement FloatLike My
"""
S = "export My\nstruct My; raw::Float64; end\n"
V = "[My(1.0), My(2.0)]"
u(call, r = "Any") = "export go\nfunction go()\nreturn $call\nend\n"
w(sig, body) = "export f\nfunction f$sig\nreturn $body\nend\n"
Vt = "(v::Vector{T})"
RING = """
export Ring, f
struct Ring{T}; items::Vector{T}; end
Base.iterate(b::Ring{T}, i::Int) where {T} = i > length(b.items) ? nothing : (b.items[i], i + 1)
Base.iterate(b::Ring{T}) where {T} = iterate(b, 1)
Base.length(b::Ring{T}) where {T} = length(b.items)
Base.eltype(::Type{Ring{T}}) where {T} = T
@implement Reiterable{T} Ring{T} where {T}
"""
MK = "export ring\nfunction ring(v::Vector{T})::Ring{T} where {T}\nreturn Ring{T}(v)\nend\n"
RW = RING * "function f(b::Ring{T})::Int where {T}\nn = 0\nfor x in b\nn += 1\nend\nreturn n\nend\n"
