# (a) what a person writes with Base and the standard library only
using Statistics, DelimitedFiles
include(joinpath(ENV["UDIR"], "data.jl"))
#--- work
writedata(ENV["SCR"])
cell(T, s) = s == "" ? missing : parse(T, s)
function readv(p)
    ls = readlines(p)
    [(site = String(a), day = parse(Int, b), count = cell(Int, c), temp = cell(Float64, d)) for (a, b, c, d) in split.(ls[2:end], ',')]
end
rows = readv(joinpath(ENV["SCR"], "visits.csv"))
sites = Dict(String(a) => (b == "" ? missing : String(b)) for (a, b) in split.(readlines(joinpath(ENV["SCR"], "sites.csv"))[2:end], ','))
kept = filter(r -> !ismissing(r.count) && r.day <= 20, rows)
groups = Dict{String,Vector{Int}}()
for r in kept; push!(get!(() -> Int[], groups, r.site), r.count); end
for (s, v) in sort!(collect(groups); by = first); println(s, " ", mean(v), " ", std(v), " ", median(v)); end
temps = [r.temp for r in rows]
println(mean(skipmissing(temps)), " ", count(ismissing, temps), " ", extrema(skipmissing(temps)))
println(coalesce.(temps, mean(skipmissing(temps)))[1:5])
joined = [merge(r, (region = get(sites, r.site, missing),)) for r in kept]
println(unique(getfield.(joined, :region)))
sort!(joined; by = r -> (r.site, r.day))
hist = zeros(Int, 5)
for r in rows; ismissing(r.count) || (hist[min(5, 1 + r.count ÷ 8)] += 1); end
println(hist)
f(v) = (println(length(v), " ", sum(skipmissing(v)), " ", v); maximum(skipmissing(v)))
f(Any[1, 2, 3]); f([1, missing, 3]); f([1, nothing, 3] .=== nothing)
col = vcat([r.count for r in rows], [1, 2]); println(length(col), " ", eltype(col))
col2 = vcat([1.5, 2.0], [missing], [3]); println(col2, " ", sum(skipmissing(col2)))
opt = [tryparse(Float64, s) for s in ("1.0", "x", "3")]
println(something.(opt, 0.0), filter(!isnothing, opt))
writedlm(joinpath(ENV["SCR"], "out.tsv"), [r.count for r in joined])
println(readdlm(joinpath(ENV["SCR"], "out.tsv"))[1:3])
