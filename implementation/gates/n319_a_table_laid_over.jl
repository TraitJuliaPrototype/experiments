# Gate (stage join, E-994, findings 981 and 990; compiler §4.8): code of Julia's own (its owner is `nothing`) looks methods up in Julia's table alone. A method of another
# table (`Base.Experimental.@MethodTable`) does not end it, also where that code found that no method covers all of a call. A method of Julia's table still ends it, and a
# method of the other table still ends code of an interpreter that looks there.
# Before: the library's `show(::IO, ::AbstractString, x)`, laid over for a build, ended Base's `_print_matrix`, and the first display of a vector compiled it again (230 ms).
# Fails before: julia c6ebde54d0.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n319_a_table_laid_over.jl
const CC = Core.Compiler
fails = 0; check(what, ok) = (ok || (global fails += 1); println(ok ? "PASS " : "FAIL ", what))
g(io::IO, x) = 0
h(xs) = g(stdout, "a", xs...)
Base.Experimental.@MethodTable OT
struct Over <: CC.AbstractInterpreter; world::UInt; inf_cache::Vector{CC.InferenceResult}; end
Over() = Over(Base.get_world_counter(), CC.InferenceResult[])
CC.InferenceParams(::Over) = CC.InferenceParams(); CC.OptimizationParams(::Over) = CC.OptimizationParams()
CC.get_inference_world(i::Over) = i.world; CC.get_inference_cache(i::Over) = i.inf_cache; CC.cache_owner(::Over) = :n319
CC.method_table(i::Over) = CC.OverlayMethodTable(i.world, OT)
const MI = (precompile(h, (Vector{Any},)); only(Base.specializations(only(methods(h)))))
function codes(owner)
    out = Any[]; ci = MI.cache
    while true
        ci.owner === owner && push!(out, ci)
        isdefined(ci, :next) || return out; ci = ci.next
    end
end
Base.invokelatest(Base.return_types, h, (Vector{Any},); interp = Base.invokelatest(Over))
holds(owner) = any(ci -> ci.max_world == typemax(UInt), codes(owner))
check("both have code: Julia's own, and the interpreter's", holds(nothing) && holds(:n319))
Base.Experimental.@overlay OT g(io::IO, x::AbstractString, d) = 5
check("a method laid over ends no code of Julia's own", holds(nothing))
check("it ends the code of the interpreter that looks there", !holds(:n319))
g(io::IO, x::AbstractString, d) = 6
check("a method of Julia's table ends Julia's code", !holds(nothing))
check("and the new code calls it", Base.invokelatest(h, Any[1]) == 6)
# the case of the finding, in a process that has loaded nothing else
said = readchomp(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) -e '
    ours() = [ci for m in methods(Base._print_matrix) for mi in Base.specializations(m) for ci in (isdefined(mi, :cache) ? (mi.cache,) : ()) if ci.owner === nothing && ci.max_world == typemax(UInt)]
    n = length(ours()); using TraitWorld; print(n > 0, " ", length(ours()) == n)'`)
check("`using TraitWorld` ends no code of `Base._print_matrix`", said == "true true")
fails == 0 || (println("n319_a_table_laid_over: FAILED: ", fails); exit(1))
println("n319_a_table_laid_over: OK")
