# Programs over a table without a schema and with one: which are known in full, so that a small binary builds from them. UNION=1: before this stage.      julia programs.jl
using TraitWorld, TraitTables, TraitCSV
using TraitTables.TableCore: TableCore, addcolumn!, Table
const Cell = get(ENV, "UNION", "") == "1" ? Union{Missing,Float64} : TraitTables.Option{Float64}
struct Visit; group::String; hour::Int; conc::Cell; end
plain() = (t = TableCore.emptytable(); addcolumn!(t, "x", [0.5, 1.5]); addcolumn!(t, "s", ["a", "b"]); t)
gaps() = (t = TableCore.emptytable(); addcolumn!(t, "x", Cell[0.5, missing]); addcolumn!(t, "s", ["a", "b"]); t)
read_(s) = TraitCSV.parse(s, Visit)
const P = ["summary_text" => t -> length(TraitTables.summary_text(t)), "describe" => t -> length(describe(t)), "floats" => t -> length(floats(t, TableCore.colnames(t)[1]; skipmissing = true)),
           "rows, describe" => t -> length(describe(TableCore.rows(t, [1]))), "sortby" => t -> length(sortby(t, TableCore.colnames(t)[1])), "dropmissing" => t -> length(dropmissing(t)), "dropmissing, describe" => t -> length(describe(dropmissing(t)))]
for (name, f) in P
    a = (args::Vector{String}) -> f(plain()); b = (args::Vector{String}) -> f(gaps()); c = (args::Vector{String}) -> f(read_(args[1]))
    r = [fully_typed(g, (Vector{String},)) for g in (a, b, c)]
    println("PROGRAM\t", name, "\t", join([isfullytyped(x) ? "known" : "$(length(x.sites)) sites" for x in r], "\t"))
end
