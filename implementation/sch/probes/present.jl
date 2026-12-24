using TraitTables, TraitTables.TableCore
struct Visit; group::String; hour::Int; conc::Union{Missing, Float64}; end
f(::Type{S}) where S = TableCore.present(S, (:conc,)); g(::Type{S}) where S = TableCore.selected(S, (:conc,))
println(Base.infer_effects(TableCore.present, (Type{Visit}, Tuple{Symbol})), " ", Base.infer_effects(TableCore.selected, (Type{Visit}, Tuple{Symbol})))
println(code_typed(f, (Type{Visit},)), code_typed(g, (Type{Visit},)))
dm(t) = dropmissing(t, :conc)
println(code_typed(dm, (Table{Visit},); optimize = false))
println(code_typed(dm, (Table{Visit},)))
