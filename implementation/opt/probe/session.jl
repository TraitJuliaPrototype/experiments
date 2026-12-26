# The CSV session of ../../uni/session.jl by the packages' pages of this stage: a schema's column that may be empty is `Option{Float64}`; with UNION=1 it is written as before,
# `Union{Missing,Float64}`, for the reference (own-julia, the ports before this stage). Steps are the same, and four more at the end.      julia session.jl
using TraitWorld, TraitTables, TraitCSV, TraitMakie
one(s) = first(replace(s, r"\s+" => " "), 220)
const LAST = Ref{Any}(nothing)
function step(f, name)
    r = try LAST[] = Base.invokelatest(f); "works\t" * one(sprint(show, MIME"text/plain"(), LAST[]; context = :limit => true))
    catch e; "RAISES\t" * one(sprint(showerror, e)) end
    println("STEP\t", name, "\t", r); flush(stdout)
    return LAST[]
end
const FILE = joinpath(mktempdir(), "visit.csv")
write(FILE, "group,hour,conc\nlow,1,0.5\nhigh,2,\nlow,3,2.5\nhigh,4,1.5\n")
const Cell = get(ENV, "UNION", "") == "1" ? Union{Missing,Float64} : TraitTables.Option{Float64}
struct Visit; group::String; hour::Int; conc::Cell; end
struct Strict; group::String; hour::Int; conc::Float64; end
for (how, t) in ("look" => step(() -> TraitCSV.read(FILE), "read to look"), "schema" => step(() -> TraitCSV.read(FILE, Visit), "read at a schema"))
    s(f, n) = step(f, "$how: $n")
    s(() -> t, "show")
    s(() -> describe(t), "describe"); s(() -> TraitTables.summary_text(t), "summary_text"); s(() -> TraitTables.numericnames(t), "numericnames")
    s(() -> t.conc, "t.conc"); s(() -> t[2], "row t[2]"); s(() -> [r.conc for r in t], "for row in t")
    s(() -> select(t, :conc, :hour), "select"); s(() -> head(t, 2), "head"); s(() -> length(t), "count rows"); s(() -> count(ismissing, t.conc), "count(ismissing, t.conc)")
    s(() -> t[t.group .== "low", :], "filter by another column"); s(() -> t[t.conc .> 1, :], "filter t.conc .> 1"); s(() -> t[coalesce.(t.conc .> 1, false), :], "filter coalesce.(t.conc .> 1, false)")
    s(() -> t[.!ismissing.(t.conc), :], "filter .!ismissing"); s(() -> sortby(t, :conc), "sortby(t, :conc)"); s(() -> sortby(t, :hour), "sortby(t, :hour)")
    s(() -> floats(t, :conc), "floats(t, :conc)"); s(() -> floats(t, :conc; skipmissing = true), "floats(…; skipmissing = true)")
    s(() -> (hist(t.conc); "a figure"), "hist(t.conc)"); s(() -> (hist(skipmissing(t.conc)); "a figure"), "hist(skipmissing(t.conc))")
    s(() -> (scatter(t.hour, t.conc); "a figure"), "scatter(t.hour, t.conc)")
    s(() -> sum(t.conc), "sum(t.conc)"); s(() -> sum(skipmissing(t.conc)), "sum(skipmissing(t.conc))")
    d = s(() -> dropmissing(t, :conc), "dropmissing(t, :conc)")
    s(() -> d.conc, "then d.conc"); s(() -> (hist(d.conc); "a figure"), "then hist(d.conc)"); s(() -> describe(d), "then describe(d)"); s(() -> floats(d, :conc), "then floats"); s(() -> dropmissing(t), "dropmissing(t)")
    s(() -> TraitTables.table("a" => t.conc, "b" => Union{Int,String}[1, "x", 2, 3]), "a table with a column of Union{Int, String}")
    u = LAST[]
    s(() -> describe(u), "Int|String: describe"); s(() -> floats(u, "b"), "Int|String: floats"); s(() -> sortby(u, :b), "Int|String: sortby")
end
step(() -> TraitCSV.read(FILE, Strict), "read at a schema without Missing")
step(() -> TraitCSV.read(FILE; types = [Cell[], String[]]), "read, types given")
step(() -> (c = Union{Int,Float64}[]; TraitCSV.CSVCore.parsecell!(c, "1", 1, 1)), "parsecell! at Vector{Union{Int, Float64}}")
step(() -> TraitCSV.read(FILE; types = [Union{Int,Float64}[], String[]]), "read, types = [Union{Int, Float64}[], String[]]")
step(() -> (@eval struct Old; group::String; hour::Int; conc::Union{Missing,Float64}; end; TraitCSV.read(FILE, @eval Old)), "read at a schema with Union{Missing,Float64}")
step(() -> coalesce(TraitCSV.read(FILE, Visit).conc[2], 0.0), "coalesce of an empty cell")
step(() -> [r.conc == 0.5 for r in TraitCSV.read(FILE, Visit)], "a cell compared with ==")
step(() -> TraitCSV.read(FILE, Visit).conc[1] + 1, "arithmetic on a cell")
