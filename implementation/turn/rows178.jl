# the corpus's first ROWS rows (default 178) in one session, with no profiler (one_session.jl has one)
using TraitWorld
const D = joinpath(@__DIR__, "../must-refuse")
ids = [Base.include(Module(), joinpath(D, "rows", f)).id for f in filter(endswith(".jl"), sort(readdir(joinpath(D, "rows"))))][1:parse(Int, get(ENV, "ROWS", "178"))]
append!(empty!(ARGS), ids)
t = @elapsed Base.include(Main, joinpath(D, "run.jl"))
println("== ", length(ids), " rows in ", round(t; digits = 1), " s; entries checked again ", TraitWorld.Bounds.RECHECKED[], "; heap ", round(Base.gc_live_bytes() / 1e9; digits = 2), " GB")
