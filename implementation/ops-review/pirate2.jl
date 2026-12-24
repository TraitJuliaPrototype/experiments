# pirate2.jl : a pirate that defines what is missing itself, as plain piracy, and then declares; and what the strict mode says. (stage ops, finding 694)
using TraitWorld
module Own; struct W; v::Float64; end
for f in (:+, :-, :*, :/); @eval Base.$f(a::W, b::W) = W($f(a.v, b.v)); end; for f in (:(==), :<, :<=, :isless, :isequal); @eval Base.$f(a::W, b::W) = $f(a.v, b.v); end
for f in (:abs, :sqrt, :zero, :one); @eval Base.$f(a::W) = W($f(a.v)); end; Base.zero(::Type{W}) = W(0.0); Base.isnan(a::W) = isnan(a.v); Base.hash(a::W, h::UInt) = hash(a.v, h)
Base.eps(a::W) = W(eps(a.v)); Base.typemax(a::W) = W(Inf); Base.oftype(::W, x::Int) = W(Float64(x)); Base.oftype(::W, x::Float64) = W(x); end
module Pir; using TraitWorld; import ..Own: W; end
decl() = try Core.eval(Pir, :(@implement FloatLike W)); "declared" catch e; sprint(showerror, e) end
e = decl(); println("first: ", first(e, 200))
ms = [strip(l) for l in split(e, "\n") if startswith(l, "      ")]; println(length(ms), " missing")
for l in ms
    ex = Meta.parse(l); f = ex.args[1]; as = ex.args[2:end]; ps = [Expr(:(::), Symbol(:a, i), a.args[end]) for (i, a) in enumerate(as)]
    any(a -> a.args[end] === :Int64, as) && (as = as)
    val(i, a) = a.args[end] === :W ? :($(Symbol(:a, i)).v) : a.args[end] === :Int64 ? Symbol(:a, i) : :Float64
    body = :($f($((val(i, a) for (i, a) in enumerate(as))...))); f in (:(==), :<, :<=, :isinf, :isfinite, :iszero) || (body = :(W($body)))
    Core.eval(Pir, Expr(:(=), Expr(:call, :(Base.$f), ps...), body))
end
println("after its own methods: ", first(decl(), 300)); println("W in FloatLike: ", Base.invokelatest(() -> Own.W <: FloatLike))
