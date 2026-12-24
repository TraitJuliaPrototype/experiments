# rules.jl: `dropmissing(t, :conc)`, `select` and `dropmissing(t)` at the call's type, in a function and at the top; run with and without --check-bounds=yes (Pkg.test's)
using TraitWorld, TraitTables
struct Visit
    group::String
    hour::Int
    conc::Union{Missing, Float64}
end
const TC = TraitTables.Schemas
f(t) = dropmissing(t, :conc)
g(t) = select(t, :conc, :hour)
h(t) = dropmissing(t)
println("present ", Base.return_types(() -> Val(TC.present(Visit, (:conc,))), Tuple{}), " ", Base.infer_effects(TC.present, Tuple{Type{Visit}, Tuple{Symbol}}))
for F in (f, g, h); println(F, " ", Base.return_types(F, Tuple{Table{Visit}})); end
println("anonymous ", Base.return_types(t -> dropmissing(t, :conc), Tuple{Table{Visit}}))
