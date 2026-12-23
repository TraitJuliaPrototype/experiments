# E-921, the demonstrator's program `ode` (two solvers, ODECore and its packages)
include("onepass.jl"); ENV["ODE_PLAIN"] = "0"; ENV["ODE_AD"] = "0"
module App; using TraitWorld; include_string(App, replace(read(joinpath(ENV["B5R"], "experiments/implementation/w135/apps/ode.jl"), String), "include(\"verify.jl\")" => "nothing", "include(\"jllhole.jl\")" => "", "(@main)" => "tmain")); end
compare("ode", Tuple{typeof(App.tmain),Vector{String}}; detail = 60)
get(ENV, "WARM", "0") == "1" && (println("-- again, warm"); compare("ode", Tuple{typeof(App.tmain),Vector{String}}; detail = 60))
