ENV["ODE_PLAIN"] = "0"; ENV["ODE_AD"] = "0"
module App; using TraitWorld; include_string(App, replace(read(joinpath(ENV["ROOT"], "experiments/implementation/w135/apps/ode.jl"), String), "include(\"verify.jl\")" => "nothing", "include(\"jllhole.jl\")" => "", "(@main)" => "tmain")); end
