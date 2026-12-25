# says.jl <program.jl>...: what a session's check from nothing says of each
using TraitWorld
for f in ARGS; m = Module(:P); Core.eval(m, :(include(x) = Base.include($m, x))); Base.include(m, f); r = Base.invokelatest(() -> fully_typed(getglobal(m, :main), (Vector{String},))); println("== ", basename(f), " ", isfullytyped(r)); show(stdout, MIME("text/plain"), r); println("\n raising ", length(r.raising)); end
