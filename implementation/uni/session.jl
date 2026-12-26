# E-1012: a CSV with an empty cell in a column of numbers, by the libraries' pages. Per step: what it gives today, or what it raises; and the
# packages' methods that a union is inside the types of, with their verdict under the rule (`Bounds.union_verdict`).   julia session.jl
using TraitWorld, TraitTables, TraitCSV, TraitMakie
include("at_types.jl")
const B = TraitWorld.Bounds
const CORES = (TraitTables.TableCore, TraitCSV.CSVCore, TraitMakie.PlotCore)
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
struct Visit; group::String; hour::Int; conc::Union{Missing,Float64}; end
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
step(() -> TraitCSV.read(FILE; types = [Union{Missing,Float64}[], String[]]), "read, types given")
step(() -> (c = Union{Int,Float64}[]; TraitCSV.CSVCore.parsecell!(c, "1", 1, 1)), "parsecell! at Vector{Union{Int, Float64}}")
step(() -> TraitCSV.read(FILE; types = [Union{Int,Float64}[], String[]]), "read, types = [Union{Int, Float64}[], String[]]")

# the methods run at a union inside a type: `RULE` the proposed rule's verdict, `ASKED` the other rule's at each signature run
inside(T) = T isa Union ? inside(T.a) || inside(T.b) : T isa UnionAll ? inside(Base.unwrap_unionall(T)) : T isa DataType && T.name !== Tuple.name && any(p -> p isa Union || p isa Type && inside(p), T.parameters)
for M in CORES, m in B.bounds_entries(M)
    at = [mi.specTypes for mi in Base.specializations(m) if any(inside, (Base.unwrap_unionall(mi.specTypes)::DataType).parameters)]
    v = B.union_verdict(m; open = false)
    # the other rule, at the types the session ran it at
    for s in at
        Base.isdispatchtuple(s) || continue
        a = Base.invokelatest(AtTypes.build, s); println("ASKED\t", nameof(M), "\t", B.entry_name(m), "\t", a[1], "\t", one(string(s)), "\t", one(a[2]))
    end
    println("RULE\t", nameof(M), "\t", B.entry_name(m), ":", m.line, "\t", v[1], "\t", isempty(at) ? "not run at a union here" : "run at a union", "\t", v[2] === nothing ? "" : string(basename(string(v[2].file)), ":", v[2].line, " ", one(string(v[2].what))), "\t", isempty(at) ? "" : one(string(at[1])))
end
