# (b) the same steps with DataFrames and CSV
using DataFrames, CSV, Statistics
include(joinpath(ENV["UDIR"], "data.jl"))
#--- work
writedata(ENV["SCR"])
df = CSV.read(joinpath(ENV["SCR"], "visits.csv"), DataFrame)
sites = CSV.read(joinpath(ENV["SCR"], "sites.csv"), DataFrame)
println(describe(df))
kept = filter(:count => !ismissing, df); kept = kept[kept.day .<= 20, :]
kept2 = subset(df, :count => c -> c .> 10; skipmissing = true)
println(combine(groupby(kept, :site), :count => mean, :temp => (t -> mean(skipmissing(t))) => :temp, nrow))
println(combine(groupby(df, :site), [:count, :temp] .=> (x -> sum(skipmissing(x)))))
j = leftjoin(kept, sites; on = :site); println(first(j, 5))
println(first(sort(j, [:region, :count]), 5), nrow(innerjoin(df, sites; on = :site)))
d2 = dropmissing(df, :count); d2.bin = [min(5, 1 + c ÷ 8) for c in d2.count]; println(sort(combine(groupby(d2, :bin), nrow), :bin))
df.temp2 = coalesce.(df.temp, mean(skipmissing(df.temp)))
df.flag = ifelse.(df.temp2 .> 20, "warm", nothing)
println(unique(df.flag), unstack(combine(groupby(df, [:site, :flag]), nrow), :site, :flag, :nrow))
println(vcat(first(df, 2), DataFrame(site = ["west"], day = [1]); cols = :union))
f(v) = (println(length(v), " ", sum(skipmissing(v))); maximum(skipmissing(v)))
f(Any[1, 2, 3]); f([1, missing, 3]); println(vcat(df.count, [1.5])[1:3])
println(DataFrame(a = Any[1, "x"], b = [nothing, 2]))
CSV.write(joinpath(ENV["SCR"], "out.csv"), j)
