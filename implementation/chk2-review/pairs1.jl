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
# 704 and its kin: a method of Julia's undeclared function at Julia's container of My, reached through Julia's code
p("704-any-iterate", w("(v::Vector{T})::Bool where {T}", "any(x -> x === x, v)"), S * "Base.iterate(v::Vector{My})::String = \"no pair\"", u("f($V)"))
p("sum-iterate", w("(v::Vector{T})::T where {T <: FloatLike}", "sum(v)"), NUM * "Base.iterate(v::Vector{My})::String = \"no pair\"", u("f($V)"))
p("sum-sum", w("(v::Vector{T})::T where {T <: FloatLike}", "sum(v)"), NUM * "Base.sum(v::Vector{My})::String = \"s\"", u("f($V)"))
p("sum-mapreduce", w("(v::Vector{T})::T where {T <: FloatLike}", "sum(v)"), NUM * "Base.mapreduce(f::typeof(identity), op::typeof(Base.add_sum), v::Vector{My})::String = \"s\"", u("f($V)"))
p("sum-addsum", w("(v::Vector{T})::T where {T <: FloatLike}", "sum(v)"), NUM * "Base.add_sum(a::My, b::My)::String = \"s\"", u("f($V)"))
p("sort-sort", w("(v::Vector{T})::Vector{T} where {T <: FloatLike}", "sort(v)"), NUM * "Base.sort(v::Vector{My})::Int = 1", u("f($V)"))
p("sort-sort!", w("(v::Vector{T})::Vector{T} where {T <: FloatLike}", "sort(v)"), NUM * "Base.sort!(v::Vector{My})::Int = 1", u("f($V)"))
p("sort-copymutable", w("(v::Vector{T})::Vector{T} where {T <: FloatLike}", "sort(v)"), NUM * "Base.copymutable(v::Vector{My})::Int = 1", u("f($V)"))
p("sort-right", w("(v::Vector{T})::Vector{T} where {T <: FloatLike}", "sort(v)"), NUM * "Base.sort!(v::Vector{My})::Vector{My} = v", u("f($V)"); want = :ok)
p("copy", w("(v::Vector{T})::Vector{T} where {T}", "copy(v)"), S * "Base.copy(v::Vector{My})::Int = 1", u("f($V)"))
p("copy-right", w("(v::Vector{T})::Vector{T} where {T}", "copy(v)"), S * "Base.copy(v::Vector{My})::Vector{My} = v", u("f($V)"); want = :ok)
p("reverse-similar", w("(v::Vector{T})::Vector{T} where {T}", "reverse(v)"), S * "Base.similar(v::Vector{My})::Int = 1", u("f($V)"))
p("reverse-reverse", w("(v::Vector{T})::Vector{T} where {T}", "reverse(v)"), S * "Base.reverse(v::Vector{My})::Int = 1", u("f($V)"))
p("map-setindex", w("(v::Vector{T})::Vector{T} where {T}", "filter(x -> x === x, v)"), S * "Base.setindex!(v::Vector{My}, x::My, i::Int)::Int = error(1, \"a\" + 1)", u("f($V)"))
# a method of Julia's undeclared function at the number itself
p("abs2", w("(x::T)::T where {T <: FloatLike}", "abs2(x)"), NUM * "Base.abs2(x::My)::String = \"a\"", u("f(My(2.0))"))
p("abs2-right", w("(x::T)::T where {T <: FloatLike}", "abs2(x)"), NUM * "Base.abs2(x::My)::My = x", u("f(My(2.0))"); want = :ok)
p("max", w("(x::T)::T where {T <: FloatLike}", "max(x, x)"), NUM * "Base.max(x::My, y::My)::String = \"a\"", u("f(My(2.0))"))
p("maximum-max", w("(v::Vector{T})::T where {T <: FloatLike}", "maximum(v)"), NUM * "Base.max(x::My, y::My)::String = \"a\"", u("f($V)"))
p("maximum-max-right", w("(v::Vector{T})::T where {T <: FloatLike}", "maximum(v)"), NUM * "Base.max(x::My, y::My)::My = x < y ? y : x", u("f($V)"); want = :ok)
p("isapprox", w("(x::T)::Bool where {T <: FloatLike}", "isapprox(x, x)"), NUM * "Base.isapprox(x::My, y::My)::String = \"a\"", u("f(My(2.0))"))
p("in-equal", w("(v::Vector{T})::Bool where {T}", "v[1] in v"), S * "Base.:(==)(x::My, y::My)::String = \"a\"", u("f($V)"))
p("print-show", w("(x::T)::String where {T}", "string(x)"), S * "Base.show(io::IO, x::My) = error(sin(\"a\"))", u("f(My(2.0))"))
p("unique-hash", w("(v::Vector{T})::Vector{T} where {T}", "unique(v)"), S * "Base.hash(x::My, h::UInt)::String = \"a\"", u("f($V)"))
p("set-isequal", w("(v::Vector{T})::Int where {T}", "length(Set{T}(v))"), S * "Base.isequal(x::My, y::My)::String = \"a\"\nBase.hash(x::My, h::UInt)::UInt = h", u("f($V)"))
# W's own family, and its own functions
RING = """
export Ring, f
struct Ring{T}; items::Vector{T}; end
Base.iterate(b::Ring{T}, i::Int) where {T} = i > length(b.items) ? nothing : (b.items[i], i + 1)
Base.iterate(b::Ring{T}) where {T} = iterate(b, 1)
Base.length(b::Ring{T}) where {T} = length(b.items)
Base.eltype(::Type{Ring{T}}) where {T} = T
@implement Reiterable{T} Ring{T} where {T}
"""
RW = RING * "function f(b::Ring{T})::Int where {T}\nn = 0\nfor x in b\nn += 1\nend\nreturn n\nend\n"
p("ring-iterate", RW, "using ..W\n" * S * "Base.iterate(b::Ring{My})::String = \"a\"", u("f(Ring{My}($V))"))
p("ring-length", RING * "function f(b::Ring{T})::Int where {T}\nreturn length(b)\nend\n", "using ..W\n" * S * "Base.length(b::Ring{My})::String = \"a\"", u("f(Ring{My}($V))"))
p("ring-collect", RING * "function f(b::Ring{T})::Vector{T} where {T}\nr = T[]\nfor x in b\npush!(r, x)\nend\nreturn r\nend\n", "using ..W\n" * S * "Base.push!(v::Vector{My}, x::My)::Int = 1 + length(\"a\" * 1)", u("f(Ring{My}($V))"))
