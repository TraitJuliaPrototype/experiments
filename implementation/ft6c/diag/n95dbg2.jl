using TraitWorld
const TW = TraitWorld
module PAbs
using TraitWorld
@warn_not_fully_typed @trait_module
export bump, bump2
abstract type Shape end
struct Square <: Shape
    s::Float64
end
const LAST = Ref{Shape}(Square(0.0))
width(x::Shape) = 1.0
function bump(x::Float64)::Float64
    LAST[] = Square(x)
    return width(identity(LAST[])) + 1.0
end
function bump2(x::Float64)::Float64
    y = Base.inferencebarrier(Square(x))::Shape        # a value the check cannot follow, asserted
    return width(identity(y)) + 1.0
end
end
println("residuals: ", [(r[1].name, r[3]) for (f, v) in TW._RESIDUALS for r in v])
module QAbs
using TraitWorld, ..PAbs
struct Circle <: PAbs.Shape end
Base.identity(::Circle) = "a circle"
end
println("plain inference of bump: ", Base.return_types(PAbs.bump, (Float64,)), " bump2: ", Base.return_types(PAbs.bump2, (Float64,)))
for f in (PAbs.bump, PAbs.bump2)
    r = TW.fully_typed_by_type(Tuple{typeof(f), Float64}; package = true)
    println(f, ": nomethods ", [x.call for x in vcat(r.nomethods, r.nomethods_reported, r.nomethods_elsewhere)], " refusals ", r.refusals)
end
for a in TW.check_added_behaviour(QAbs); show(stdout, MIME"text/plain"(), a); println(); end
# T-185, by the verdicts
module UW
using TraitWorld
@warn_not_fully_typed @trait_module
function mapS(f::Callable{Tuple{T}, S}, ::Type{S}, v::Vector{T})::Vector{S} where {T, S}
    out = Vector{S}(undef, length(v)); for i in eachindex(v); out[i] = f(v[i]); end; return out
end
end
es = TW._entries(UW.mapS)
for m in methods(UW.mapS); println(m.sig, " => ", [v.kind for v in TW._declared_verdicts(m, es)]); end
