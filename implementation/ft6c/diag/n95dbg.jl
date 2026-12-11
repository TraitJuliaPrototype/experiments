using TraitWorld
const TW = TraitWorld
module PAbs
using TraitWorld
@enforce_fully_typed @trait_module
export bump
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
end
println("residuals: ", [(nameof(r[2]), r[3]) for (f, v) in TW._RESIDUALS for r in v])
module QAbs
using TraitWorld, ..PAbs
struct Circle <: PAbs.Shape end
Base.identity(::Circle) = "a circle"
end
items = Any[]
for pm in methods(identity)
    pm.module === QAbs || continue
    println("pm ", pm.sig, " own ", TW._names_own_type(pm.sig, TW._package_root(QAbs)))
    TW._residual_items!(items, pm, TW._package_root(QAbs), Base.get_world_counter())
end
println("items: ", length(items), " ", [(it[2].name, it[3].sig) for it in items])
for it in items
    r = TW.fully_typed_by_type(it[3].sig; package = true)
    println("nomethods ", [x.call for x in vcat(r.nomethods, r.nomethods_reported, r.nomethods_elsewhere)], " refusals ", r.refusals)
end
println("Base.return_types: ", Base.return_types(identity, (PAbs.Shape,)))
println(TW.check_added_behaviour(QAbs))
