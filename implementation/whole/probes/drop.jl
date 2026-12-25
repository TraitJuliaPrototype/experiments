# dropmissing over a large table, seconds (least of 7), and what it allocates
using TraitTables
n = 10^6; t = TraitTables.table("a" => Union{Missing,Float64}[i % 20 == 0 ? missing : i / 3 for i in 1:n], "b" => collect(1:n), "c" => [string(i) for i in 1:n])
dropmissing(t); GC.gc()
println("dropmissing, 10^6 rows of 3 columns: ", round(1000 * minimum(@elapsed(dropmissing(t)) for _ in 1:7); digits = 1), " ms, ", round((@allocated dropmissing(t)) / 1e6; digits = 1), " MB; types ", typeof.(getfield(dropmissing(t), 2)))
