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
for k in 1:6
    @eval struct $(Symbol(:C, k)) <: PAbs.Shape end
    @eval Base.identity(c::$(Symbol(:C, k))) = c
end
end
println("plain inference of bump: ", Base.return_types(PAbs.bump, (Float64,)), " bump2: ", Base.return_types(PAbs.bump2, (Float64,)))
for f in (PAbs.bump, PAbs.bump2)
    r = TW.fully_typed_by_type(Tuple{typeof(f), Float64}; package = true)
    println(f, ": nomethods ", [x.call for x in vcat(r.nomethods, r.nomethods_reported, r.nomethods_elsewhere)], " refusals ", r.refusals)
end
for a in TW.check_added_behaviour(QAbs); show(stdout, MIME"text/plain"(), a); println(); end
