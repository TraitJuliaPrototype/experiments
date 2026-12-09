# The gate of FT-0 (the plan's §4): on TraitTables the audit gives the review's hand results (its §6.5, finding 4):
#   - nine methods at `Column` with the cell type open (eight written bare, `c::Column`, one with `where {E}`);
#   - `cellstring`'s two refusals below `show(io, MIME"text/plain", t)`, at a cell type the package never saw.
#     julia gate.jl logs/audit-tables-<tag>.tsv
rows = [split(l, '\t') for l in eachline(ARGS[1])]
h = Dict(n => i for (i, n) in enumerate(rows[1]))
rows = rows[2:end]
col = filter(r -> "Column" in split(r[h["open_traits"]], ","), rows)
println("methods at Column with the cell type open: ", length(col))
for r in col; println("    ", r[h["method"]]); end
sh = filter(r -> startswith(r[h["method"]], "show(io::IO, ::MIME{Symbol(\"text/plain\")}, t::Table)"), rows)
ok1 = length(col) == 9
ok2 = length(sh) == 1 && sh[1][h["refusals"]] == "2" && count("TableCore.cellstring]", sh[1][h["refusal_list"]]) == 2
length(sh) == 1 && println("show(io, MIME\"text/plain\", t): refusals ", sh[1][h["refusals"]], ": ", sh[1][h["refusal_list"]])
println(ok1 && ok2 ? "GATE PASS" : "GATE FAIL")
exit(ok1 && ok2 ? 0 : 1)
