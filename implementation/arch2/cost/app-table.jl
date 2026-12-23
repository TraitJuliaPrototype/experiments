ENV["TABLE_PLAIN"] = "0"
module App; using TraitWorld; include_string(App, replace(read(joinpath(ENV["ROOT"], "experiments/implementation/w135/apps/table.jl"), String), "include(\"verify.jl\")" => "nothing", "(@main)" => "tmain")); end
