# The review of ne4, question 5: the switch and the preference. One step per process (switch.sh runs them in order).
using TraitWorld
step = ARGS[1]
compiled = isdefined(TraitWorld, :Bounds)
println("step ", step, ": engine compiled in ", compiled, "; JULIA_TW_ENGINE=", get(ENV, "JULIA_TW_ENGINE", ""))
tryshow(f, what) = try r = f(); println("  ", what, ": returned ", r) catch e; println("  ", what, ": raised ", typeof(e), ": ", first(replace(sprint(showerror, e), r"\s+" => " "), 220)) end
if step == "off"
    # the engine not compiled in: every way to switch it on errors
    tryshow(() -> TraitWorld.check_bounds(Main), "check_bounds(Main)")
    tryshow(() -> TraitWorld.bounds_engine!(true), "bounds_engine!(true)")
    for mode in ("@enforce_fully_typed", "@warn_not_fully_typed")
        src = "module SW_$(mode[2:5])\nusing TraitWorld\n$mode @trait_module\nexport rs5\nfunction rs5(x::A, y::B)::Int where {A, B}\n    if x isa B\n        return \"same type\"\n    end\n    return 1\nend\nend\n"
        tryshow(() -> (include_string(Main, src); "defined"), "RS5 in $mode with JULIA_TW_ENGINE=$(get(ENV, "JULIA_TW_ENGINE", ""))")
    end
else
    # a package's image: written by a precompile process with or without the switch, loaded with it
    id1 = Base.identify_package("Q4Pkg"); id2 = Base.identify_package("Q4Pkg2")
    println("  before the load, an image of Q4Pkg that serves: ", Base.isprecompiled(id1), "; of Q4Pkg2: ", Base.isprecompiled(id2))
    tryshow(() -> (@eval using Q4Pkg; "loaded"), "using Q4Pkg (RS5's package)")
    tryshow(() -> (@eval using Q4Pkg2; "loaded"), "using Q4Pkg2")
    if compiled
        B = TraitWorld.Bounds
        println("  PASSED in this process: ", Dict(string(k) => v for (k, v) in B.PASSED), "; _PACKAGE_CHECKED: ", collect(keys(TraitWorld._PACKAGE_CHECKED)))
    end
    if isdefined(Main, :Q4Pkg)
        tryshow(() -> Base.invokelatest(getglobal(Main, :Q4Pkg).rs5p, 1, 2), "rs5p(1, 2) at run time")
    end
    if isdefined(Main, :Q4Pkg2)
        # a downstream module checked in this process, its obligation on the loaded package's code
        src = "module SW_Down\nusing TraitWorld, Q4Pkg2\n@enforce_fully_typed @trait_module\nexport down\ndown(n::Int)::Int = rest16(n) + 1\nend\n"
        tryshow(() -> (include_string(Main, src); "defined"), "a downstream module calling Q4Pkg2.rest16 at Int")
        # the edit path after the load: another module's later method of the package's `helper` (X16's edit)
        tryshow(() -> (include_string(Main, "module SW_Pirate\nimport Q4Pkg2\nQ4Pkg2.helper(x::Int) = \"an int\"\nend\n"); "defined"), "X16's later method of Q4Pkg2.helper")
        tryshow(() -> Base.invokelatest(getglobal(Main, :Q4Pkg2).pick16, 1), "pick16(1) at run time after it")
    end
end
