# E-566: fed line by line to a REPL over the trait forks (run.sh). The session's work first, then two programs
# written at the prompt, each a function of a CSV file's name: run, checked with `fully_typed`, built with
# `make_executable`. Lines between `# program <name>` and `# end` are also what run.sh builds on vanilla.
_m(s) = println("T ", s, " ", time())
using CSV, DataFrames, Statistics, TraitWorld
D = ENV["DATA"]; OUT = ENV["OUT"]; nothing
df = CSV.read(joinpath(D, "people.csv"), DataFrame);
df
describe(df)
sort(df, [:city, :income], rev = [false, true])
combine(groupby(df, :city), :income => mean ∘ skipmissing => :mean_income, nrow)
_m("session")
# program csvdf
function csvdf(args::Vector{String})
    df = CSV.read(args[1], DataFrame)
    println(Core.stdout, "rows ", nrow(df), " columns ", ncol(df))
    d = sort(df, 1)
    println(Core.stdout, "first ", d[1, 1])
    return 0
end
# end
# program city_report
function city_report(args::Vector{String})
    df = CSV.read(args[1], DataFrame)
    g = sort(combine(groupby(df, :city), :income => mean ∘ skipmissing => :mean_income, nrow), :mean_income, rev = true)
    println(Core.stdout, nrow(df), " rows, ", nrow(g), " cities")
    for i in 1:nrow(g)
        println(Core.stdout, g[i, :city], "  ", round(g[i, :mean_income]; digits = 2), "  ", g[i, :nrow])
    end
    return 0
end
# end
csvdf([joinpath(D, "people.csv")])
city_report([joinpath(D, "people.csv")])
_m("programs")
r1 = fully_typed(csvdf, (Vector{String},))
println("CHECK csvdf: fully typed ", isfullytyped(r1), ", sites ", length(r1.sites), ", session sites ", length(r1.session_sites), ", complete ", r1.complete)
_m("check_csvdf")
r2 = fully_typed(city_report, (Vector{String},))
println("CHECK city_report: fully typed ", isfullytyped(r2), ", sites ", length(r2.sites), ", session sites ", length(r2.session_sites), ", complete ", r2.complete)
_m("check_city_report")
try; p = make_executable(csvdf, joinpath(OUT, "csvdf")); println("BUILT csvdf ", filesize(p), " bytes"); catch e; println("BUILD csvdf failed: ", sprint(showerror, e)[1:min(end, 20000)]); end
_m("build_csvdf")
try; p = make_executable(city_report, joinpath(OUT, "city_report")); println("BUILT city_report ", filesize(p), " bytes"); catch e; println("BUILD city_report failed: ", sprint(showerror, e)[1:min(end, 20000)]); end
_m("build_city_report")
exit()
