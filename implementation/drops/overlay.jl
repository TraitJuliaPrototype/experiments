# Does a method laid over in a table of its own end code that found "no method covers all of it" in Julia's table? Run it with each julia.
g(io::IO, x) = 0
h(xs) = g(stdout, "a", xs...)
precompile(h, (Vector{Any},))
ci = only(Base.specializations(only(methods(h)))).cache; before = ci.max_world == typemax(UInt)
Base.Experimental.@MethodTable OT
mid = ci.max_world == typemax(UInt)
Base.Experimental.@overlay OT g(io::IO, x::AbstractString, d) = 5
println(VERSION, " limit ", ci.edges[3], " valid before ", before, " ", mid, ", after the overlay ", ci.max_world == typemax(UInt))
