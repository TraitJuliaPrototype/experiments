# off.jl <pkgs case>: package B's code in a module with the engine off (the library as users get it): is it refused?
using TraitWorld
println("engine ", isdefined(TraitWorld, :Bounds) ? "on" : "off")
for c in ARGS
    s = read(joinpath(@__DIR__, "pkgs", c, "PkB", "src", "PkB.jl"), String)
    println("== ", c, " ", try include_string(Main, s); "loads" catch e; while e isa LoadError; e = e.error; end; "REFUSED " * first(replace(sprint(showerror, e), r"\s+" => " "), 300) end)
end
