# What a script's author writes where a call is refused, each run on the build with Groups' first version, and the judge's value beside it.
const PLAIN = false
using TraitWorld
include("data.jl")
redirect_stderr(devnull) do; include_string(Main, replace(read(joinpath(@__DIR__, "first/src/Groups.jl"), String), "@enforce_fully_typed @trait_module" => "@warn_not_fully_typed @trait_module"), "Groups.jl"); end
using .Groups
judge = Dict{Tuple{String,String},String}()
for l in eachline(joinpath(@__DIR__, "logs/plain.log")); startswith(l, "J\t") || continue; p = split(l, '\t'); judge[(p[2], p[3])] = p[4] * "\t" * p[5]; end
const V = Dict(COLUMNS)
function show1(col, f, code)
    o = try "value\t" * say(Core.eval(Main, Meta.parse(code))) catch e; "raises\t" * first(replace(sprint(showerror, e), r"\s+" => " "), 200); end
    j = get(judge, (col, f), "")
    println(rpad(col, 24), " ", rpad(f, 8), " ", rpad(code, 78), " ", o == j ? "as v1.13.2: " : startswith(o, "raises") ? "RAISES: " : "another value: ", split(o, '\t')[2], o == j || startswith(o, "raises") ? "" : "   (v1.13.2: " * last(split(j, '\t')) * ")")
end
v(c) = V[c]
for (c, f, code) in [
    ("Union{Int,Float64}", "sorted", "sorted(v(\"Union{Int,Float64}\"))"), ("Union{Int,Float64}", "sorted", "sorted(Float64.(v(\"Union{Int,Float64}\")))"), ("Union{Int,Float64}", "order", "order(Float64.(v(\"Union{Int,Float64}\")))"),
    ("Union{Missing,Float64}", "sorted", "sorted(v(\"Union{Missing,Float64}\"))"), ("Union{Missing,Float64}", "sorted", "sorted(convert(Vector{Base.Option{Float64}}, v(\"Union{Missing,Float64}\")))"),
    ("Union{Missing,Float64}", "sorted", "sorted(collect(skipmissing(v(\"Union{Missing,Float64}\"))))"), ("Union{Missing,Float64}", "mean", "mean(collect(skipmissing(v(\"Union{Missing,Float64}\"))))"),
    ("Union{Int,String}", "sorted", "sorted(string.(v(\"Union{Int,String}\")))"),
    ("Any, one type", "sorted", "sorted(identity.(v(\"Any, one type\")))"), ("Any, two numbers", "sorted", "sorted(Float64.(v(\"Any, two numbers\")))"), ("Real", "sorted", "sorted(Float64.(v(\"Real\")))"), ("Real", "mean", "mean(Float64.(v(\"Real\")))"),
    ("boxes of Comparable", "sorted", "sorted([getfield(x, :object)::Float64 for x in v(\"boxes of Comparable\")])"),
    ("Date", "sorted", "sorted(v(\"Date\"))"), ("Date", "sorted", "(@implement Base.Comparable Date; Base.invokelatest(sorted, v(\"Date\")))"), ("Date", "extent", "Base.invokelatest(extent, v(\"Date\"))"),
    ("Option{Float64}", "extent", "extent(v(\"Option{Float64}\"))"),
    ("Union{Nothing,Int}", "counts", "counts(v(\"Union{Nothing,Int}\"))")]
    Base.invokelatest(show1, c, f, code)
end
