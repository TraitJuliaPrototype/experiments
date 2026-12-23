# E-921, K3: `table` with the members counted as the types made in reachable code (the review's count)
include("onepass.jl"); ENV["TABLE_PLAIN"] = "0"
module App; using TraitWorld; include_string(App, replace(read(joinpath(ENV["B5R"], "experiments/implementation/w135/apps/table.jl"), String), "include(\"verify.jl\")" => "nothing", "(@main)" => "tmain")); end
compare("table", Tuple{typeof(App.tmain),Vector{String}}; detail = 30, mode = :made)
