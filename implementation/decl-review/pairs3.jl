# decl-review, choice 2: a package's own number (a family, as Measurement{T} and a dual number are) beside a Float64 and an Int; a user's functions at FloatLike and Floatable
include(joinpath(@__DIR__, "..", "chk2-review", "parts_of.jl"))
FAM(rules, impl = "@implement FloatLike Du{V} where {V <: FloatLike}", extra = "") = """
export Du
struct Du{V <: FloatLike} <: Real; v::V; d::V; end
Du{V}(n::Int) where {V <: FloatLike} = Du{V}(oftype(zero(V), n), zero(V))
Du{V}(n::Float64) where {V <: FloatLike} = Du{V}(oftype(zero(V), n), zero(V))
$rules
Base.:+(a::Du{V}, b::Du{V}) where {V <: FloatLike} = Du{V}(a.v + b.v, a.d + b.d)
Base.:-(a::Du{V}, b::Du{V}) where {V <: FloatLike} = Du{V}(a.v - b.v, a.d - b.d)
Base.:-(a::Du{V}) where {V <: FloatLike} = Du{V}(-a.v, -a.d)
Base.:*(a::Du{V}, b::Du{V}) where {V <: FloatLike} = Du{V}(a.v * b.v, a.v * b.d + a.d * b.v)
Base.:/(a::Du{V}, b::Du{V}) where {V <: FloatLike} = Du{V}(a.v / b.v, (a.d * b.v - a.v * b.d) / (b.v * b.v))
Base.:<(a::Du{V}, b::Du{V}) where {V <: FloatLike} = a.v < b.v
Base.:<=(a::Du{V}, b::Du{V}) where {V <: FloatLike} = a.v <= b.v
Base.isless(a::Du{V}, b::Du{V}) where {V <: FloatLike} = isless(a.v, b.v)
Base.zero(::Type{Du{V}}) where {V <: FloatLike} = Du{V}(zero(V), zero(V))
Base.one(::Type{Du{V}}) where {V <: FloatLike} = Du{V}(one(V), zero(V))
Base.isequal(a::Du{V}, b::Du{V}) where {V <: FloatLike} = isequal(a.v, b.v)
Base.:(==)(a::Du{V}, b::Du{V}) where {V <: FloatLike} = a.v == b.v
Base.hash(a::Du{V}, h::UInt) where {V <: FloatLike} = hash(a.v, h)
Base.abs(a::Du{V}) where {V <: FloatLike} = Du{V}(abs(a.v), a.d)
Base.isnan(a::Du{V}) where {V <: FloatLike} = isnan(a.v)
Base.eps(a::Du{V}) where {V <: FloatLike} = Du{V}(eps(a.v), zero(V))
Base.typemax(::Type{Du{V}}) where {V <: FloatLike} = Du{V}(typemax(zero(V)), zero(V))
Base.sqrt(a::Du{V}) where {V <: FloatLike} = Du{V}(sqrt(a.v), a.d / (sqrt(a.v) + sqrt(a.v)))
$extra
$impl
"""
RI = "Base.promote_rule(::Type{Du{V}}, ::Type{Int}) where {V <: FloatLike} = Du{V}\n"
RS = RI * "Base.promote_rule(::Type{Du{V}}, ::Type{V}) where {V <: FloatLike} = Du{V}"                       # (as comp's Uncertain writes it)
RW = "Base.promote_rule(::Type{Du{V}}, ::Type{S}) where {V <: FloatLike, S <: Real} = Du{promote_type(V, S)}"    # (as ForwardDiff and Measurements write it)
RF = RI * "Base.promote_rule(::Type{Du{V}}, ::Type{Float64}) where {V <: FloatLike} = Du{V}"                     # (what the statement asks for)
FL(b, r = "T") = "export f\nfunction f(x::T)::$r where {T <: FloatLike}\nreturn $b\nend\n"
D64 = "Du{Float64}(1.0, 1.0)"; D32 = "Du{Float32}(1.0f0, 1.0f0)"
for (fam, R) in (("same", RS), ("wide", RW), ("self", RF), ("int", RI)), (tn, x) in (("64", D64), ("32", D32)), (bn, b) in (("half", "0.5 * x"), ("int", "2 * x"), ("add", "x + 0.5"), ("lt", "x < 0.5 ? x : x"))
    p("fam-$fam-$tn-$bn", FL(b), FAM(R), u("f($x)"); want = :ok)
end
p("fam-none-64", FL("0.5 * x"), FAM(""), u("f($D64)"); want = :ok)
p("fam-none-32", FL("0.5 * x"), FAM(""), u("f($D32)"); want = :ok)
p("fam-wide-f64only", FL("0.5 * x"), FAM(RW, "@implement FloatLike Du{Float64}"), u("f($D64)"); want = :ok)
p("fam-wide-arith", "export f\nfunction f(x::T)::T where {T <: Arithmetic}\nreturn x * x + one(x)\nend\n", FAM(RW, "@implement Arithmetic Du{V} where {V <: FloatLike}"), u("f($D32)"); want = :ok)
p("fam-wide-arith-store", "export f\nfunction f(v::Vector{T})::T where {T <: Arithmetic}\nv[1] = 2\nreturn v[1]\nend\n", FAM(RW, "@implement Arithmetic Du{V} where {V <: FloatLike}"), u("f([$D32])"); want = :ok)
# a declared conversion of the family from a Float64, that says something false at one member
p("fam-conv-false", "export f\nfunction f(v::Vector{T})::T where {T <: FloatLike}\nv[1] = 0.5\nreturn v[1]\nend\n", FAM(RS, "@implement FloatLike Du{V} where {V <: FloatLike}", "Base.convert(::Type{Du{Float32}}, x::Float64)::Du{Float64} = Du{Float64}(x)"), u("f([$D32])"))
# a Floatable of a package's, right and false
FN(m_) = "export My\nstruct My <: Real; raw::Float64; end\n$m_\n@implement Floatable My\n"
MEAN = "export f\nfunction f(v::Vector{T})::Float64 where {T <: Floatable}\ns = 0.0\nfor x in v\ns += Float64(x)\nend\nreturn s / length(v)\nend\n"
p("floatable", MEAN, FN("Base.Float64(x::My)::Float64 = x.raw"), u("f($V)"); want = :ok)
p("floatable-none", MEAN, FN(""), u("f($V)"))
p("floatable-f32", MEAN, FN("Base.Float64(x::My)::Float32 = 1.0f0"), u("f($V)"))
p("floatable-raises", MEAN, FN("Base.Float64(x::My)::Float64 = error(\"no\")"), u("f($V)"))
# no promotion with a Float64 and a unit: a length times a number
UNIT = "export Me\nstruct Me <: Real; raw::Float64; end\nBase.:+(a::Me, b::Me) = Me(a.raw + b.raw)\nBase.:-(a::Me, b::Me) = Me(a.raw - b.raw)\nBase.:-(a::Me) = Me(-a.raw)\nBase.zero(::Type{Me}) = Me(0.0)\n@implement Additive Me\n"
p("unit-sum", "export f\nfunction f(v::Vector{T})::T where {T <: Additive}\ns = zero(T)\nfor x in v\ns += x\nend\nreturn s\nend\n", UNIT, u("f([Me(1.0), Me(2.0)])"); want = :ok)
