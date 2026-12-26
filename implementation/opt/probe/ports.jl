# Today's ports given columns of `Option`: which steps of the CSV session work as they are, which need the ports' change.   julia ports.jl
using TraitWorld, TraitTables, TraitCSV, TraitMakie, Statistics
include("Options.jl"); using .Options
# (the trait's owner declares it: tried from `Options`, it is refused as a pirate's)
Core.eval(TraitCSV.CSVCore, :(const Option = $(Options.Option)))
Core.eval(TraitCSV.CSVCore, :(@implement CSVColumn{Option{T}} Vector{Option{T}} where {T <: CSVCell} begin
        parsecell!(c, s, a, b) = b < a ? (push!(c, Option{T}(missing)); true) : (x = tryparse(T, cellat(s, a, b)); x === nothing ? false : (push!(c, Option{T}(x)); true))
        emptylike(c) = Option{T}[]
    end))
one(s) = first(replace(s, r"\s+" => " "), 260)
step(f, name) = (r = try "works\t" * one(sprint(show, MIME"text/plain"(), Base.invokelatest(f); context = :limit => true)) catch e; "RAISES\t" * one(sprint(showerror, e)) end; println("STEP\t", name, "\t", r); flush(stdout))
const FILE = joinpath(mktempdir(), "visit.csv"); write(FILE, "group,hour,conc\nlow,1,0.5\nhigh,2,\nlow,3,2.5\nhigh,4,1.5\n")
struct Visit; group::String; hour::Int; conc::Option{Float64}; end
const t = Base.invokelatest(TraitCSV.read, FILE, Visit)
step(() -> t, "show"); step(() -> describe(t), "describe"); step(() -> TraitTables.numericnames(t), "numericnames"); step(() -> t.conc, "t.conc"); step(() -> t[2], "t[2]")
step(() -> t[t.group .== "low", :], "filter by another column"); step(() -> t[t.conc .> 1, :], "t[t.conc .> 1, :]"); step(() -> t[coalesce.(t.conc, 0) .> 1, :], "t[coalesce.(t.conc, 0) .> 1, :]"); step(() -> t[.!ismissing.(t.conc), :], "t[.!ismissing.(t.conc), :]")
step(() -> t[map.(x -> x > 1, t.conc), :], "t[map.(x -> x > 1, t.conc), :]")
step(() -> sortby(t, :conc), "sortby(t, :conc)"); step(() -> floats(t, :conc), "floats(t, :conc)"); step(() -> floats(t, :conc; skipmissing = true), "floats(…; skipmissing = true)")
step(() -> (hist(t.conc); "a figure"), "hist(t.conc)"); step(() -> (hist(skipmissing(t.conc)); "a figure"), "hist(skipmissing(t.conc))"); step(() -> (scatter(t.hour, t.conc); "a figure"), "scatter(t.hour, t.conc)")
step(() -> mean(skipmissing(t.conc)), "mean(skipmissing(t.conc))"); step(() -> count(ismissing, t.conc), "count(ismissing, t.conc)")
step(() -> dropmissing(t, :conc), "dropmissing(t, :conc)"); step(() -> dropmissing(t, :conc).conc, "then .conc"); step(() -> schema(t, :Visit), "schema(t, :Visit)")
step(() -> sum(r.conc[] for r in t if !ismissing(r.conc)), "sum(r.conc[] for r in t if !ismissing(r.conc))")
