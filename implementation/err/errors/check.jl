# julia --project check.jl <handler …>: the check of each handler, its verdict and its refusals
using TraitWorld
include(joinpath(@__DIR__, "cases.jl"))
for h in (isempty(ARGS) ? string.(keys(Cases.HANDLERS)) : ARGS)
    f = getfield(Cases, Symbol(h))
    t = @elapsed r = fully_typed(f, (Vector{String},))
    println("==== ", h, ": ", isfullytyped(r) ? "fully typed" : "REFUSED $(length(r.sites)) + $(length(r.nomethods))", "; by name: ", first.(r.by_name), "; ", round(t; digits = 2), " s")
    foreach(x -> println("   BY NAME ", x[1], ": ", replace(x[2], r"\s+" => " ")), r.by_name)
    isfullytyped(r) && continue
    show(stdout, MIME"text/plain"(), r); println()
    foreach(x -> println("   RAW ", replace(x, r"\s+" => " ")), r.refusals)
end
