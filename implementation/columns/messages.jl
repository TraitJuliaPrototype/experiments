# What a script sees today where no method takes the call: the text that Julia prints, for five calls that a rule refuses.   one.sh messages.jl
# (No rule is built. A method that the rule keeps out of the call is taken away here, and Julia prints its error as it is; the candidate then stands in the list by hand, last line.)
const PLAIN = false
using TraitWorld
include("data.jl")
redirect_stderr(devnull) do; include_string(Main, replace(read(joinpath(@__DIR__, "first/src/Groups.jl"), String), "@enforce_fully_typed @trait_module" => "@warn_not_fully_typed @trait_module"), "Groups.jl"); end
const V = Dict(COLUMNS)
for (f, c, rule) in ((:sorted, "Union{Int,Float64}", "S, O, Ci, C'"), (:sorted, "Union{Int,String}", "S, O, Ci, C'"), (:mean, "Union{Float32,Float64}", "S, O, Ci, C'"), (:order, "boxes of Comparable", "S, O, Ci, C'"), (:counts, "Union{Missing,Float64}", "C'"), (:sorted, "Union{Missing,Float64}", "every rule, today too"))
    println("== $f at ", typeof(V[c]), "   ($rule)")
    g = getglobal(Main.Groups, f)
    println("   ", replace(sprint((io, e) -> showerror(io, e), MethodError(g, (V[c],), Base.get_world_counter()); context = :color => false), "\n" => "\n   "))
end
