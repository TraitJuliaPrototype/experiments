# 754's reach: every trait of the loaded packages with an operation at the type, and whether it was read at a stand-in before (a same-type operation).
#     PROG=attype_list.jl bash path.sh attype
using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations
const TW = TraitWorld; const CC = Core.Compiler
seen = Set{Any}()
mods = copy(Base.loaded_modules_array())
for m in mods, n in names(m; all = true, imported = false)       # (submodules are added as they are met)
    c = isdefined(m, n) && !Base.isdeprecated(m, n) ? getglobal(m, n) : nothing
    c isa Module && parentmodule(c) === m && !(c in mods) && push!(mods, c)
end
for m in mods, n in names(m; all = true, imported = false)
    (isdefined(m, n) && !Base.isdeprecated(m, n)) || continue
    X = getglobal(m, n)
    X isa Type || continue
    u = Base.unwrap_unionall(X)
    (u isa DataType && isabstracttype(u) && parentmodule(u) === m && !(u in seen)) || continue
    push!(seen, u)
    at = try TW.istrait(u) && TW._at_type_trait(u) catch; false end
    at && println("TRAIT ", m, ".", n, CC.same_type_set(u) ? ": read at a stand-in before" : ": NEW")
end
println(length(seen), " abstract types")
