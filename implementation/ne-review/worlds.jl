# E-659 (the review of the new engine): what Julia's native inference costs to compile when the bounds engine calls it
# from the latest world (as `Bounds._julia_rt` does, `CC.typeinf_ext(nat, mi, …)`) against the compiler's world (as
# Julia's reflection runs an explicit `NativeInterpreter`, `Base.invoke_in_typeinf_world`), after the library's load.
#     julia --startup-file=no [--project=<TraitWorld tree>] worlds.jl <lib|nolib> <latest|typeinf>
const CC = Base.Compiler
lib, mode = ARGS[1], ARGS[2]
t0 = time()
lib == "lib" && @eval using TraitWorld
tload = time() - t0
@eval f_probe(x) = x + 1
mi = Base.invokelatest(() -> CC.specialize_method(only(methods(f_probe)), Tuple{typeof(f_probe), Int}, Core.svec()))
Base.cumulative_compile_timing(true)
c0 = Base.cumulative_compile_time_ns()
t = @elapsed begin
    nat = CC.NativeInterpreter()
    if mode == "latest"
        Base.invokelatest(CC.typeinf_ext, nat, mi, CC.SOURCE_MODE_NOT_REQUIRED)
    else
        Base.invoke_in_typeinf_world(CC.typeinf_ext, nat, mi, CC.SOURCE_MODE_NOT_REQUIRED)
    end
end
c1 = Base.cumulative_compile_time_ns()
println("worlds: julia ", Base.GIT_VERSION_INFO.commit_short, ", ", lib, " ", mode, ": load ", round(tload; digits = 2),
        " s; the first native inference ", round(t; digits = 3), " s, of which compiling ", round((c1[1] - c0[1]) / 1e9; digits = 3),
        " s (recompiling ", round((c1[2] - c0[2]) / 1e9; digits = 3), " s)")
