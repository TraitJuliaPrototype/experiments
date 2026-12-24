using TraitTables, TraitTables.Schemas
struct Visit; group::String; hour::Int; conc::Union{Missing, Float64}; end
f(::Type{S}) where S = Schemas.present(S, (:conc,)); g(::Type{S}) where S = Schemas.selected(S, (:conc,))
println(Base.infer_effects(Schemas.present, (Type{Visit}, Tuple{Symbol})), " ", Base.infer_effects(Schemas.selected, (Type{Visit}, Tuple{Symbol})))
println(code_typed(f, (Type{Visit},)), code_typed(g, (Type{Visit},)))
dm(t) = dropmissing(t, :conc)
println(code_typed(dm, (Table{Visit},); optimize = false))
println(code_typed(dm, (Table{Visit},)))
