# the demonstration session, step by step to the binary's (7), then its `main` on each file; or steps.jl, each function called
const F, STOP = ARGS[1], get(ARGS, 2, "")
if STOP == ""
    Base.include(Main, F)
    for n in sort!(filter(n -> startswith(string(n), "step_"), names(Main; all = true, imported = false)); by = string)
        println(n, " => ", try repr(Base.invokelatest(getglobal(Main, n), "visit1.csv")) catch e; "RAISES " * first(sprint(showerror, e), 200) end)
    end
else
    for p in split(read(F, String), r"^#-- "m)[2:end]
        name, body = split(p, '\n'; limit = 2)
        startswith(name, STOP) && break
        println("step ", name); include_string(Main, body, "session, step $name")
    end
    for f in ("visit1.csv", "visit2.csv", "full.csv", "wrongtype.csv"); println("main ", f, " => ", try Base.invokelatest(getglobal(Main, :main), [f, "out-$f.png"][1:1]) catch e; first(sprint(showerror, e), 200) end); end
end
