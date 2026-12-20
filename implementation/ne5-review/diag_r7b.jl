# The review of ne5: R7B's verdict read directly (the entry's result and its notes): why an entry whose every run raises
# passes. Run as rows are, with the engine compiled in: julia --project=<TraitWorld> diag_r7b.jl
using TraitWorld
r = include(joinpath(@__DIR__, "rows", "r7b_finalizer_called.jl"))
include_string(Main, r.package)
M = Main.R5_P7B
rep = TraitWorld.check_bounds(M)
for v in rep.verdicts
    println(v.method.name, ": ", v.verdict, ", result ", v.rt, ", faults ", length(v.faults), ", residuals ", length(v.residuals),
            ", obligations ", length(v.obligations))
    for o in v.obligations
        println("  obligation ", o.sig, " from ", o.caller.name)
    end
    for c in v.record
        println("  call ", c.kind, " ", c.sig)
    end
end
println("Julia's own result of the obligation: ", Base.return_types(setproperty!, Tuple{M.Cell7B, Symbol, String}))
println("Julia's own result of push!(::Vector{Int}, ::String): ", Base.return_types(push!, Tuple{Vector{Int}, String}))
exit(0)
