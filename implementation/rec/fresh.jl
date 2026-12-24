# fresh.jl <entries> : what does the check kept between the questions save? `fully_typed` at the ports' entries (orders.jl's), one after another: with the check kept, and with an empty one for each.
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Random
const TW = TraitWorld; const CC = Base.Compiler; const N = parse(Int, ARGS[1])
MODS = [m for (k, m) in Base.loaded_modules if k.name in ("TraitCSV", "TraitTables", "TraitMakie", "TraitDifferentialEquations", "ODECore")]
within(m, r) = m === r || (parentmodule(m) !== m && within(parentmodule(m), r))
es = Core.MethodInstance[]
Base.visit(Core.methodtable) do m
    m isa Method && any(r -> within(m.module, r), MODS) || return
    for mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) && Base.isdispatchtuple(mi.specTypes) && mi.cache.owner === nothing && push!(es, mi); end
end
sort!(es; by = m -> string(m.specTypes)); shuffle!(Xoshiro(1), es); es = es[1:min(end, N)]
round_(x) = round(x; digits = 3)
ask(mi) = isfullytyped(TW.fully_typed_by_type(mi.specTypes))
function empty_check!(); k = get(TW._CHECKS_KEPT, TW._build_base(), nothing); k === nothing || (CC.closed_drop!(k, Base.get_world_counter()); delete!(TW._CHECKS_KEPT, TW._build_base())); end
foreach(ask, es)          # (compiles the check's own code)
for round in 1:2
    empty_check!(); t = [@elapsed(ask(e)) for e in es]; v = map(ask, es)
    f = [(empty_check!(); @elapsed(ask(e))) for e in es]; w = map(e -> (empty_check!(); ask(e)), es)
    println("ROUND ", round, " ", length(es), " entries; kept ", round_(sum(t)), " s, median ", round_(sort(t)[end÷2]), ", max ", round_(maximum(t)), "; empty for each ", round_(sum(f)), " s, median ", round_(sort(f)[end÷2]), ", max ", round_(maximum(f)), "; verdicts yes ", count(v), " and ", count(w), ", differ ", count(v .!= w))
end
