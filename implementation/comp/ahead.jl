# ahead.jl : what the library says beside the bounds check: `builds_ahead` of each package, `program_report` of each program's main.
using TraitWorld, Lab
for p in (:Uncertain, :RingBuffers, :SortedMaps, :Numerics, :TextTables, :Lab)
    M = Base.require(Main, p); r = try builds_ahead(M) catch e; e end
    println("AHEAD\t", p); println(first(sprint(show, MIME"text/plain"(), r), 6000))
end
for f in ("prog", "closed")
    m = Module(Symbol(f)); Base.include(m, joinpath(@__DIR__, "plain", f * ".jl"))
    println("PROGRAM\t", f); println(first(sprint(show, MIME"text/plain"(), Base.invokelatest(program_report, Base.invokelatest(getglobal, m, :main), (Vector{String},))), 6000))
end
