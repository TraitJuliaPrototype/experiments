#!/usr/bin/env python3
"""ablate.py <out-dir>: the final session's definitions as a program, whole and with one line changed at a time; each
file asks the build's own check (`fully_typed`) about `main` and says ok or refused, with the first refusals."""
import re, sys, os
here = os.path.dirname(os.path.abspath(__file__))
s = open(here + "/sessions/final.jl").read()
p = re.split(r'^#-- (.*)\n', s, flags=re.M)[1:]
d = {}
for k, v in zip(p[::2], p[1::2]): d[k] = v
keep = ["1 using", "2 histogram", "3 a column of the type it must have", "3 the schema", "3 the fit: a function", "3 the samples of a group",
        "4 the simulation: a function", "5 the plot: a function", "6 another right-hand side", "7 one function of a path", "7 a main"]
base = "".join(d[k] for k in keep)
base_untyped = base.replace("TraitCSV.read(path; types = (Int[], Union{Missing, Float64}[], String[]))", "TraitCSV.read(path)")
assert base != base_untyped
def ch(*prs):
    t = base
    for a, b in prs:
        assert a in t, a
        t = t.replace(a, b)
    return t
fits = "fits = [fitdecay(samples(d, g)...) for g in unique(d.group)]"
pr = '''println(g, ": c0 = ", round(f.c0; digits = 3), ", k = ", round(f.k; digits = 4), ", after a day ", round(c; digits = 3))'''
column = d["3 a column of the type it must have"]
ct = d["7 a main"]
V = {
 "final": base,
 "rhs-without-nothing": ch(("    nothing\nend\n", "end\n")),
 "columns-as-read": ch((column, "column(t, name, T) = t[name]\n")),
 "columns-asserted": ch((column, "column(t, name, T) = t[name]::T\n")),
 "columns-converted": ch((column, "column(t, name, T) = convert(T, t[name])\n")),
 "missing-not-converted": ch(("Float64.(d.conc[rows])", "d.conc[rows]")),
 "map-do": ch((fits, "fits = map(g -> fitdecay(samples(d, g)...), unique(d.group))")),
 "msg-as-declared": ch(("e.msg::String", "e.msg")),
 "showerror": ch((ct, '''main(args::Vector{String}) = try; analyze(args[1]); 0; catch e; println(stderr, "decay: ", sprint(showerror, e)); 1; end\n''')),
 "schema-in-a-signature": ch((column, ""), (d["3 the schema"], "analyze(group::Vector{String}, hour::Vector{Int}, conc::Vector{Union{Missing, Float64}}, t) = analyze((; group, hour, conc), t)\n"),
     ("function analyze(path)\n    t = TraitCSV.read(path; types = (Int[], Union{Missing, Float64}[], String[]))\n    d = columns(t)\n", 'analyze(path) = (t = TraitCSV.read(path; types = (Int[], Union{Missing, Float64}[], String[])); analyze(t["group"], t["hour"], t["conc"], t))\nfunction analyze(d, t)\n')),
 "schema-in-a-struct": ch((d["3 the schema"], "struct Visit; group::Vector{String}; hour::Vector{Int}; conc::Vector{Union{Missing, Float64}}; end\ncolumns(t) = Visit(t[\"group\"], t[\"hour\"], t[\"conc\"])\n"), (column, "")),
 "interpolation": ch((pr, 'println("$g: c0 = $(round(f.c0; digits = 3)), k = $(round(f.k; digits = 4)), after a day $(round(c; digits = 3))")')),
 "printf": ch((pr, '@printf("%s: c0 = %.3f, k = %.4f, after a day %.3f\\n", g, f.c0, f.k, c)'), ("Statistics\n", "Statistics, Printf\n")),
 "println-a-named-tuple": ch((pr, "println(g, \" \", f)")),
 "println-a-vector": ch((pr, "println(sol.u[end])")),
 "show-the-table": ch(("    d = columns(t)\n", "    d = columns(t)\n    print(t)\n")),
 "print-the-summary": ch(("    d = columns(t)\n", "    d = columns(t)\n    print(summary_text(t))\n")),
 "sorted-groups": ch((fits, "fits = [fitdecay(samples(d, g)...) for g in sort(unique(d.group))]")),
 "a-dict-of-fits": ch((fits, fits + "\n    byname = Dict(g => fitdecay(samples(d, g)...) for g in unique(d.group)); println(byname[\"low\"].k)")),
 "bins-from-the-command-line": ch(("analyze(args[1])", "(length(args) > 1 && println(parse(Int, args[2])); analyze(args[1]))")),
 "write-the-results": ch(("    for (g, f, c)", "    open(\"fits.csv\", \"w\") do io\n        println(io, \"group,k\")\n        for (g, f) in zip(unique(d.group), fits); println(io, g, \",\", f.k); end\n    end\n    for (g, f, c)")),
 "error-of-ones-own": ch(("    d = columns(t)\n", "    isempty(t[\"hour\"]) && error(\"$path has no rows\")\n    d = columns(t)\n")),
 "types-given-as-a-vector": ch(("(Int[], Union{Missing, Float64}[], String[])", "[Int[], Union{Missing, Float64}[], String[]]")),
 "types-not-given": base_untyped,
 "a-function-never-written": ch(("    d = columns(t)\n", "    d = columns(t)\n    d2 = colums(t)\n")),
 "a-field-that-does-not-exist": ch(("    d = columns(t)\n", "    d = columns(t)\n    println(d.concentration)\n")),
 "rhs-returns-wrong-length": ch(("@. du = -p * u /", "@. du = -p[1:2] * u /")),
 "a-callback-by-interpolation": ch((", sol.u[end])", ", sol(24.0))")),
}
tail = '''
let r = fully_typed(main, (Vector{String},))
    println("VERDICT ", isfullytyped(r) ? "ok" : "refused $(length(r.sites)) + $(length(r.nomethods))")
    isfullytyped(r) || println(split(sprint(show, MIME"text/plain"(), r), "calls a build resolves are")[1])
end
'''
os.makedirs(sys.argv[1], exist_ok=True)
for k, v in V.items(): open(f"{sys.argv[1]}/{k}.jl", "w").write(v + tail)
