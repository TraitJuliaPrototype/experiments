# A table of 10^7 rows with a column of which one cell in ten is missing: the least time of five runs of each step, ms (allocations, MB). UNION=1: the reference before this stage.
using TraitWorld, TraitTables, TraitCSV, Random
Random.seed!(1)
const n = 10^7
const Cell = get(ENV, "UNION", "") == "1" ? Union{Missing,Float64} : TraitTables.Option{Float64}
struct Visit; hour::Int; conc::Cell; end
const c = Cell[rand() < 0.1 ? missing : 100rand() for _ in 1:n]
const h = rand(0:23, n)
const t = TraitTables.table("hour" => h, "conc" => c)
const io = IOBuffer(); println(io, "hour,conc"); for i in 1:10^6; println(io, h[i], ",", ismissing(c[i]) ? "" : coalesce(c[i], 0.0)); end
const text = String(take!(io))
hand(v) = (s = 0.0; for x in v; ismissing(x) || (s += coalesce(x, 0.0)); end; s)
for (name, f) in ("describe" => () -> describe(t), "dropmissing" => () -> dropmissing(t, :conc), "filter coalesce.(conc .> 50, false)" => () -> t[coalesce.(t.conc .> 50, false), :],
                  "sortby(conc)" => () -> sortby(t, :conc), "floats(…; skipmissing = true)" => () -> floats(t, :conc; skipmissing = true), "sum(skipmissing(conc))" => () -> sum(skipmissing(t.conc)),
                  "a loop by hand" => () -> hand(t.conc), "count(ismissing, conc)" => () -> count(ismissing, t.conc), "parse 10^6 rows, to look" => () -> TraitCSV.parse(text), "parse 10^6 rows, a schema" => () -> TraitCSV.parse(text, Visit))
    f(); r = [@timed(f()) for _ in 1:5]
    println("TABLE\t", name, "\t", round(1000 * minimum(x.time for x in r); sigdigits = 3), " ms\t", round(r[1].bytes / 1e6; sigdigits = 3), " MB")
end
