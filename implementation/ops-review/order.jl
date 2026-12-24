# order.jl <case> : does what `@implement` writes at one number depend on what was compiled or loaded before it?
#   none | used (a plain and a facts caller ran first) | nested (a chain of callers by facts and plain in turn, finding 661) | other (an unrelated number package, a number under AbstractFloat of its own)
using TraitWorld
TraitWorld.report_pirates!(false)
case = ARGS[1]
module Num
    using TraitWorld
    # a number whose product and quotient go through `exp`, as a logarithmic number's do
    struct W{V <: AbstractFloat} <: Number; v::V; end
    W{V}(a::W{V}) where {V <: AbstractFloat} = a; Base.promote_rule(::Type{W{V}}, ::Type{Int}) where {V <: AbstractFloat} = W{V}; Base.convert(::Type{W{V}}, n::Int) where {V <: AbstractFloat} = W(V(n))
    keep(x::AbstractFloat) = W(x)          # the module's own helper: a plain float is wrapped,
    keep(x) = x                            # anything else is left
    Base.:+(a::W{V}, b::W{V}) where {V <: AbstractFloat} = W(a.v + b.v); Base.:-(a::W{V}, b::W{V}) where {V <: AbstractFloat} = W(a.v - b.v)
    Base.:*(a::W{V}, b::W{V}) where {V <: AbstractFloat} = keep(exp((a.v * b.v)::V))     # `exp` has three methods at an AbstractFloat
    Base.:/(a::W{V}, b::W{V}) where {V <: AbstractFloat} = keep(exp((a.v / b.v)::V))
    for g in (:(==), :isequal, :<, :<=, :isless); @eval Base.$g(a::W{V}, b::W{V}) where {V <: AbstractFloat} = $g(a.v, b.v); end
    Base.hash(a::W, h::UInt) = hash(a.v, h)
    Base.zero(::Type{W{V}}) where {V <: AbstractFloat} = W(zero(V)); Base.zero(a::W{V}) where {V <: AbstractFloat} = W(zero(V)); Base.one(a::W{V}) where {V <: AbstractFloat} = W(one(V))
    for g in (:abs, :sqrt, :eps, :typemax); @eval Base.$g(a::W) = W($g(a.v)); end
    Base.isnan(a::W) = isnan(a.v); Base.oftype(::W{V}, x::Int) where {V <: AbstractFloat} = W(V(x)); Base.oftype(::W{V}, x::Float64) where {V <: AbstractFloat} = W(V(x))
end
if case == "other"; include_string(Main, """
    module Other                            # it knows nothing of Num
        for k in 1:4
            T = Symbol(:F, k); @eval struct \$T <: AbstractFloat; x::Float64; end
            @eval Base.exp(a::\$T) = \$T(exp(a.x)); @eval Base.:*(a::\$T, b::\$T) = \$T(a.x * b.x)
        end
    end""")
elseif case == "used"
    a = Num.W(1.5); println(abs2(a), max(a, a), a^2, inv(a), sign(a)); f(x) = [abs2(y) for y in x]; f(Any[a]); f(Num.W[a])
end
fs = (-, one, +, *, /, <, <=, iszero, isfinite, isinf, inv, float, sign, eps, typemax, max, min, abs2, hypot, ^)
S = Num.W; big = S(-2.0)
val(f, a...) = try string(Base.invokelatest(f, a...)) catch e; string("raises ", nameof(typeof(e))) end
for f in (abs2, inv, sign, *, hypot, float); println("INFERRED\t", f, " at the family: ", Base.infer_return_type(f, f in (*, hypot) ? Tuple{S, S} : Tuple{S})); end
probe() = join(["$f $(val(f, big))" for f in (abs2, sign, inv, float)], "; ") * "; W(-2.0)^-1 " * val(^, big, -1) * "; W^3 " * val(^, big, 3) * "; hypot " * val(hypot, big, big) * "; W/2 " * val(/, big, 2)* "; sign(Inf) " * val(sign, S(Inf)) * "; min(NaN,1) " * val(min, S(1.0), S(NaN)) 
b = probe()
was = Set(m for f in fs for m in methods(f))
Core.eval(Num, :(@implement FloatLike W{V} where {V <: AbstractFloat}))
new = [m for f in fs for m in Base.invokelatest(methods, f) if !(m in was)]
sg(m) = string(m.name, "(", join((x -> x isa Type && x <: Type ? "T" : x === Int ? "Int" : "S").(Base.unwrap_unionall(m.sig).parameters[2:end]), ","), ")")
println("WRITTEN\t", length(new), "\t", join(sort(sg.(new)), " ")); println("BEFORE\t", b); println("AFTER\t", probe())
