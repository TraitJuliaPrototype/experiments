# The phi scan's driver (E-615): run a workload in this session, then scan its code (`phiscan.jl`).
#     julia --project=<env> run_scan.jl <label> program <app.jl> [args...]   include a program, run `main(args)` (the
#                                                                             session), then scan the session's code
#                                                                             and the build's check of `main`
#     julia --project=<TraitWorld> run_scan.jl <label> corpus                 the must-refuse corpus (its run.jl), then
#                                                                             the session's code and the check of each
#                                                                             module's `main` under `Main`
#     julia --project=<env> run_scan.jl <label> script <file.jl> [args...]     include a script (a gate, the library's
#                                                                             tests), then the session's code
# The session's code: the methods of the program's own code (`PhiScan.workspace_code`: Main's modules, modules with no
# package, the workspace's packages), every specialization optimized again under its policy.
include(joinpath(@__DIR__, "phiscan.jl"))
# the workspace's root (the directory with env.sh), and the experiments tree this script is in
const ROOT = let d = @__DIR__
    while !isfile(joinpath(d, "env.sh")) && dirname(d) != d; d = dirname(d); end
    d
end
const EXP = normpath(joinpath(@__DIR__, "..", "..", ".."))
label, mode = ARGS[1], ARGS[2]
rest = ARGS[3:end]
println("# phiscan ", label, " ", mode, " ", join(rest, " "), " | julia ", Base.GIT_VERSION_INFO.commit_short)
mainmi(f) = Base.Compiler.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), Vector{String}}, 1,
                                                                        Base.get_world_counter()))::Core.MethodMatch)
if mode == "program"
    app = abspath(rest[1])
    empty!(ARGS); append!(ARGS, rest[2:end])
    t0 = time()
    Base.include(Main, app)
    rc = try
        Base.invokelatest(getglobal(Main, :main), String[rest[2:end]...])
    catch e
        println("the program raised: ", first(sprint(showerror, e), 300)); -1
    end
    println("the session's run: ", rc, " (", round(time() - t0; digits = 1), " s)")
    t0 = time(); PhiScan.scan_session(PhiScan.workspace_code(ROOT); label = "session")
    println("session scanned (", round(time() - t0; digits = 1), " s)")
    t0 = time(); PhiScan.scan_check(Any[mainmi(getglobal(Main, :main))]; label = "check")
    println("check scanned (", round(time() - t0; digits = 1), " s)")
elseif mode == "corpus"
    empty!(ARGS); append!(ARGS, rest)          # (run.jl reads row ids from ARGS)
    Base.include(Main, joinpath(EXP, "implementation", "must-refuse", "run.jl"))
    t0 = time(); PhiScan.scan_session(PhiScan.workspace_code(ROOT); label = "session")
    println("session scanned (", round(time() - t0; digits = 1), " s)")
    t0 = time(); n = 0
    for nm in names(Main; all = true)
        isdefined(Main, nm) || continue
        M = getglobal(Main, nm)
        (M isa Module && M !== Main && parentmodule(M) === Main && isdefined(M, :main)) || continue
        f = getglobal(M, :main)
        hasmethod(f, Tuple{Vector{String}}) || continue
        try
            PhiScan.scan_check(Any[mainmi(f)]; label = "check")
            global n += 1
        catch e
            println("check of ", nm, ".main failed: ", first(sprint(showerror, e), 200))
        end
    end
    println(n, " programs' checks scanned (", round(time() - t0; digits = 1), " s)")
elseif mode == "script"
    file = abspath(rest[1])
    empty!(ARGS); append!(ARGS, rest[2:end])
    try
        Base.include(Main, file)
    catch e
        println("the script raised: ", first(sprint(showerror, e), 300))
    end
    t0 = time(); PhiScan.scan_session(PhiScan.workspace_code(ROOT); label = "session")
    println("session scanned (", round(time() - t0; digits = 1), " s)")
end
PhiScan.report()
exit(0)     # (a program's `@main` is not run again at the end)
