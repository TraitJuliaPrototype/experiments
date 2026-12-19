# W-194 (E-619, p6): does `fully_typed` in a session answer for the build at a recursion over growing types? Fully typed
# code is exactly the code that compiles ahead (traits §14; compiler §2.7). The programs `prog/tt8.jl` (a recursion
# stopped at a tuple of length 8) and `prog/tt.jl` (#57873's) checked by `TraitWorld.fully_typed(main, (Vector{String},))`;
# the trimmed builds of the same programs are run by `run.sh tt8` and gate n121.
#     julia --project=<TraitWorld> p_fullytyped.jl
using TraitWorld
for name in ("tt8", "tt")
    M = Module(Symbol(name, :_ft))
    Core.eval(M, :(using TraitWorld))
    Base.include(M, joinpath(@__DIR__, "prog", "$name.jl"))
    t = time()
    r = fully_typed(getglobal(M, :main), (Vector{String},))
    println(name, ": fully typed ", isfullytyped(r), " (", round(time() - t, digits = 2), " s)")
    isfullytyped(r) || println(first(sprint(show, MIME"text/plain"(), r), 1200))
end
println("p_fullytyped: done")
