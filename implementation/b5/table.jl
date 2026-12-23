# E-921, the demonstrator's program `table` (TraitCSV, TraitTables, TableCore), its `main`
include("onepass.jl"); ENV["TABLE_PLAIN"] = "0"
module App; using TraitWorld; include_string(App, replace(read(joinpath(ENV["B5R"], "experiments/implementation/w135/apps/table.jl"), String), "include(\"verify.jl\")" => "nothing", "(@main)" => "tmain")); end
compare("table", Tuple{typeof(App.tmain),Vector{String}}; detail = 60)
get(ENV, "WARM", "0") == "1" && (println("-- again, warm"); compare("table", Tuple{typeof(App.tmain),Vector{String}}; detail = 60))
