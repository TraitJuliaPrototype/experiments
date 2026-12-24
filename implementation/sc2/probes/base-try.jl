# base.jl : what a build on the base does with definitions it has no text of. Each case: its inputs, then both builds and the run.
using TraitWorld
const dir = mktempdir()
function try_(name, inputs; quick = (true, false))
    m = gensym()
    M = Main
    for (i, t) in enumerate(inputs)
        try include_string(M, t, "REPL[$i]") catch e; println("  input $i: ", first(sprint(showerror, e), 300)) end
    end
    r = Base.invokelatest(fully_typed, Base.invokelatest(getglobal, M, :main), (Vector{String},))
    println("== ", name, ": check ", isfullytyped(r))
    println("  replayed: ", try TraitWorld._needed_definitions(inputs, :main) catch e; first(sprint(showerror, e), 600) end)
    for q in quick
        out = joinpath(dir, string(name, q))
        try
            Base.invokelatest(make_executable, Base.invokelatest(getglobal, M, :main), out; quick = q, session = inputs)
            println("  quick=$q RUN: ", read(pipeline(ignorestatus(`$out a b`); stderr = joinpath(dir, "err")), String), " | ", first(read(joinpath(dir, "err"), String), 300))
        catch e
            println("  quick=$q REFUSED: ", first(sprint(showerror, e), 900))
        end
    end
end
