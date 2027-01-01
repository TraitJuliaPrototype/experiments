# (c) Statistics and StatsBase on such columns
using Statistics, StatsBase
#--- work
x = [i % 11 == 0 ? missing : mod(7i, 40) for i in 1:200]
y = [i % 13 == 0 ? missing : 15 + mod(3i, 20) / 2 for i in 1:200]
s = collect(skipmissing(x))
println(mean(skipmissing(x)), " ", var(skipmissing(y)), " ", median(skipmissing(y)), " ", quantile(skipmissing(x), [0.25, 0.75]))
println(countmap(x)[missing], " ", mode(x), " ", modes(s), " ", length(unique(x)), " ", proportionmap(s)[7])
println(fit(Histogram, s, 0:8:40).weights, " ", fit(Histogram, collect(skipmissing(y)), nbins = 5).weights)
println(summarystats(x), summarystats(y), describe(s))
println(zscore(s)[1:3], " ", sem(s), " ", mad(s; normalize = true), " ", skewness(s), " ", kurtosis(s), " ", iqr(s))
c = completecases = findall(i -> !ismissing(x[i]) && !ismissing(y[i]), 1:200)
a = Float64[x[i] for i in c]; b = Float64[y[i] for i in c]
println(cor(a, b), " ", corspearman(a, b), " ", corkendall(a, b), " ", cov(hcat(a, b)))
println(mean(a, weights(b)), " ", std(a, fweights(ones(Int, length(a)))), " ", sample(s, 3), " ", tiedrank(s)[1:3], " ", ordinalrank(x)[1:3])
println(trim(s, prop = 0.1) |> mean, " ", geomean(b), " ", harmmean(b), " ", entropy(proportions(s)), " ", rle([1, 1, missing, missing]))
println(counts(s, 0:40)[1:3], " ", ecdf(s)(20), " ", mean(Any[1, 2, 3]), " ", median(Any[1, 2, 3]), " ", mean(x .+ y |> skipmissing))
println(mean(x), median([1.0, 2.0]), mean([[1, missing], [2, 3]]), cor(hcat(a, b)))
