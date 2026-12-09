# probe: does `_declared_fields(X)` fold at a box's field read (FT-2, the generator made ordinary code)?
using TraitWorld
const TW = TraitWorld
module P
using TraitWorld
@trait WP begin
    x::Float64
end
mutable struct S; x::Float64; end
@implement WP S
f(d::Dynamic{WP}) = d.x
end
X = P.WP
println("effects: ", Base.infer_effects(TW._declared_fields, (Type{X},)))
println("return_types: ", Base.return_types(TW._declared_fields, (Type{X},)))
println("value: ", TW._declared_fields(X))
ci = Base.code_typed(P.f, (Dynamic{X},))[1]
println(ci)
g() = TW._declared_fields(P.WP)
println(Base.code_typed(g, ())[1])
h(::Type{T}) where {T} = TW._declared_fields(T)
println(Base.code_typed(h, (Type{P.WP},))[1])
println("dynamic_field_type effects: ", Base.infer_effects(TW._dynamic_field_type, (Type{X}, Symbol)))
Base.@assume_effects :foldable function df2(::Type{X}) where {X}
    names, types, consts = Symbol[], Any[], Bool[]
    TW._fields_in!(names, types, consts, Base.unwrap_unionall(X), 0)
    return (Tuple(names), Tuple(types), Tuple(consts))
end
println("a copy in Main: ", Base.infer_effects(df2, (Type{X},)))
k() = df2(P.WP)
println(Base.code_typed(k, ())[1])
