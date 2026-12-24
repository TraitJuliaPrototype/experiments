# second.jl: what a second schema compiles (run with --trace-compile): each step at Visit, then at Sample, whose fields have
# the same types in another order, then at Third, with a cell type no column had
using TraitWorld, TraitCSV, TraitTables
mark(s) = (println(stderr, "== ", s); flush(stderr))
struct Visit; group::String; hour::Int; conc::Union{Missing, Float64}; end
struct Sample; x::Union{Missing, Float64}; site::String; n::Int; y::Union{Missing, Float64}; end
struct Third; ok::Bool; n::Int; end
const V = "group,hour,conc\nlow,1,2.5\nhigh,2,\n"; const S = "site,n,x,y,z\na,1,2.5,,1\nb,2,,1.0,2\n"; const T3 = "ok,n\ntrue,1\nfalse,2\n"
text(x) = sprint(show, MIME"text/plain"(), x)
mark("Visit: read"); t = TraitCSV.parse(V, Visit)
mark("Visit: show"); text(t); mark("Visit: describe"); describe(t); mark("Visit: dropmissing"); d = dropmissing(t, :conc)
mark("Visit: a column"); d.conc; mark("Visit: a mask"); m = d[d.group .== "low", :]; mark("Visit: a row"); t[1]; mark("Visit: iteration"); [v for v in t]; mark("Visit: sorted, head"); head(sortby(t, :hour), 1)
mark("Sample: read"); t = TraitCSV.parse(S, Sample)
mark("Sample: show"); text(t); mark("Sample: describe"); describe(t); mark("Sample: dropmissing"); d = dropmissing(t, :x)
mark("Sample: a column"); d.x; mark("Sample: a mask"); m = d[d.site .== "a", :]; mark("Sample: a row"); t[1]; mark("Sample: iteration"); [v for v in t]; mark("Sample: sorted, head"); head(sortby(t, :n), 1)
mark("Third: read"); t = TraitCSV.parse(T3, Third); mark("Third: show"); text(t); mark("Third: describe"); describe(t); mark("Third: a mask"); t[t.ok, :]
mark("end")
