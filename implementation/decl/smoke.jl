# smoke.jl: the declarations at a value, before anything is checked
using TraitWorld
const CC = Base.Compiler
f1(x::T) where {T <: FloatLike} = 0.5 * x
f2(x::T) where {T <: Floatable} = Float64(x)
println((f1(1.0f0), f1(big(1.0)), f2(true), f2(1//2), f2(0x01)))
struct My; v::Float64; end                      # a number of its own: no promotion, no Number
Base.:+(a::My, b::My) = My(a.v + b.v); Base.:-(a::My, b::My) = My(a.v - b.v); Base.:*(a::My, b::My) = My(a.v * b.v); Base.:/(a::My, b::My) = My(a.v / b.v)
Base.zero(::Type{My}) = My(0.0); Base.zero(::My) = My(0.0); Base.one(::My) = My(1.0)
Base.oftype(::My, n::Int) = My(Float64(n)); Base.oftype(::My, x::Float64) = My(x)
Base.isless(a::My, b::My) = isless(a.v, b.v); Base.:<(a::My, b::My) = a.v < b.v; Base.:<=(a::My, b::My) = a.v <= b.v; Base.:(==)(a::My, b::My) = a.v == b.v
Base.isnan(a::My) = isnan(a.v); Base.eps(a::My) = My(eps(a.v)); Base.typemax(::My) = My(Inf); Base.abs(a::My) = My(abs(a.v)); Base.sqrt(a::My) = My(sqrt(a.v)); Base.hash(a::My, h::UInt) = hash(a.v, h)
@implement FloatLike My
println((0.5 * My(3.0), My(3.0) / 2.0, max(My(3.0), 4.0), My(3.0) < 4.0, 4.0 == My(4.0), convert(My, 2), convert(My, 0.5)))
v = [My(1.0)]; v[1] = 3; push!(v, 0.25); println(v)
box = Dynamic{FloatLike}(My(2.0)); println((0.5 * box, box / 4.0, box < 3.0))
println(Float64(Dynamic{Floatable}(1//4)))
struct Pr <: Real; v::Float64; end              # a Real with the promotion of its own
Base.promote_rule(::Type{Pr}, ::Type{<:Real}) = Pr; Pr(x::Pr) = x
struct No end
try; @eval @implement Floatable No; println("NOT REFUSED"); catch e; println("refused: ", first(sprint(showerror, e), 300)); end
struct In <: Integer; v::Int; end
