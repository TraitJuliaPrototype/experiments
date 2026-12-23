# E-921, `csvdf` (E-566's program: the forks' CSV and DataFrames, plain packages with traits inside)
include("onepass.jl")
module App; using TraitWorld; include_string(App, replace(read(joinpath(ENV["B5R"], "experiments/implementation/e566/prog/csvdf.jl"), String), "(@main)" => "tmain")); end
compare("csvdf", Tuple{typeof(App.tmain),Vector{String}}; detail = 60)
