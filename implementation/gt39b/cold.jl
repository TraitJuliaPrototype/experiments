# E-654 proxy: the bounds check at a module's end cannot run in a precompile process (`install!` evals into Compiler, refused
# there), so its cost is measured in a fresh process where the library is loaded from its image: the first call (cold: the
# engine's code compiled in this process, as a precompile process would) and a second call (warm), each with Julia's compile time.
#     julia --project=<env> cold.jl <package> <module>
pkg, modname = ARGS
using TraitWorld
@eval using $(Symbol(pkg))
M = getfield(Main, Symbol(pkg)); M = getfield(M, Symbol(modname))
println("cold.jl ", modname, ": julia ", Base.GIT_VERSION_INFO.commit_short, "; load ", strip(read("/proc/loadavg", String)))
for k in 1:3
    t = @timed TraitWorld.Bounds.check_bounds(M)
    r = t.value
    v = r.verdicts
    println("call ", k, ": ", round(t.time; digits = 2), " s, of which compiling ", round(t.compile_time; digits = 2), " s (recompiling ", round(t.recompile_time; digits = 2), "); ",
            length(v), " entries, pass ", count(x -> x.verdict === :pass, v), ", refused ", count(x -> x.verdict === :refused, v), ", other ", count(x -> x.verdict ∉ (:pass, :refused), v))
end
