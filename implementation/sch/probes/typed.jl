# typed.jl: the typed table: what it shows, what is inferred, its errors
using TraitWorld, TraitCSV, TraitTables, Statistics
t0 = TraitCSV.read("visit1.csv")
display(t0); println(); display(schema(t0, :Visit)); println()
struct Visit; group::String; hour::Int; conc::Union{Missing, Float64}; end
t = TraitCSV.read("visit1.csv", Visit)
display(t); println()
display(describe(t)); println()
d = dropmissing(t, :conc); display(d); println(); println(typeof(d))
display(t[3]); println(); display(d[3]); println(); display(t0[3]); println()
display(d[d.group .== "low", :]); println()
display(select(d, :conc, :group)); println(); println(typeof(dropmissing(t)) === typeof(d), " ", typeof(dropmissing(t, :hour)))
println(typeof(t.conc), " ", typeof(t["conc"]), " ", eltype(t), " ", sum(v.hour for v in t), " ", length([v for v in t0]))
ty(f, a...) = println(rpad(string(nameof(f)), 14), only(Base.return_types(f, map(typeof, a))))
conc(t) = t.conc; ty(conc, t); ty(conc, d); ty(conc, t0)
concs(t) = t["conc"]; ty(concs, t); concy(t) = t[:conc]; ty(concy, t)
dm(t) = dropmissing(t, :conc); ty(dm, t); dma(t) = dropmissing(t); ty(dma, t); dmc(t) = dropmissing(t, :conc).conc; ty(dmc, t)
sel(t) = select(t, :conc, :group).conc; ty(sel, t)
mask(t) = t[t.group .== "low", :]; ty(mask, t); ty(mask, d)
row(t) = t[1]; ty(row, t); ty(row, d); it(t) = [v.hour for v in t]; ty(it, t); ty(it, d)
rd(p) = TraitCSV.read(p, Visit); ty(rd, "a")
bad(f) = try; f(); println("no error") catch e; println(typeof(e), ": ", sprint(showerror, e)) end
for f in ("wrong.csv", "wrongtype.csv", "none.csv"); bad(() -> TraitCSV.read(f, Visit)); end
println(size(TraitCSV.read("full.csv", Visit)))
h = "group,hour,conc\n"
bad(() -> TraitCSV.parse(h * "low,1,2\nlow,,3\n", Visit)); bad(() -> TraitCSV.parse(h * "low,1,2\n\n\"a\nb\",3,2\r\nlow,x,3\n", Visit))
bad(() -> TraitCSV.parse(h * "low,1\n", Visit)); bad(() -> TraitCSV.parse("", Visit)); bad(() -> t.foo); bad(() -> t0.foo); bad(() -> t[[true], :]); bad(() -> t[t.conc .> 1, :]); bad(() -> t[2000]); bad(() -> t[[2000], :])
bad(() -> dropmissing(t, :foo)); bad(() -> select(t, :foo)); bad(() -> TraitCSV.read("visit1.csv", Int))
struct Dose; mg::Float64; end
struct V2; group::String; d::Dose; end
struct Other; x::Int; end; struct V0; group::String; d::Other; end
bad(() -> TraitCSV.parse("group,d\nlow,1 mg\n", V0))
Base.tryparse(::Type{Dose}, s::AbstractString) = (endswith(s, " mg") || return nothing; x = tryparse(Float64, chop(s; tail = 3)); x === nothing ? nothing : Dose(x))
@implement CSVCell Dose
struct V3; d::Union{Missing,Dose}; group::Union{Missing,String}; end
display(TraitCSV.parse("group,d\nlow,1 mg\nhigh,\n,2 mg\n", V2 === V2 ? V3 : V2)); println()
display(TraitCSV.parse("group,d\nlow,1 mg\n", V2)); println(); bad(() -> TraitCSV.parse("group,d\nlow,1 mg\nlow,1 g\n", V2))
struct V4; var"conc (µ)"::String; end
display(TraitCSV.parse("\ufeffconc (µ),d\n5µ,1\n", V4)); println(); display(schema(TraitCSV.parse("conc (µ),end,2x\n5µ,1,true\n")))
