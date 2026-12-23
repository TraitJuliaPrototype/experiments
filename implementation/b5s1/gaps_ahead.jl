# E-939: the 31 written entries of `gaps.jl` (b5's): `builds_ahead`'s state of each against the closed check of the whole
# entry, which is what a build from it does. Gate n239's first half.
using TraitWorld
const CC = Base.Compiler; const TW = TraitWorld
include("gaps.jl")
r = builds_ahead(Gaps); world = Base.get_world_counter(); base = TW._build_base()
println("check ", round(r.check_seconds; digits = 2), " s, asking ", round(r.ask_seconds; digits = 2), " s, closed checks run ", r.asked)
tab = Dict{Any,Int}(); wrong = 0
for e in r.entries
    a = TW.Bounds.ask_build(e.verdict.sig, world, base)
    builds = a.state !== :fails
    k = (e.state, builds); tab[k] = get(tab, k, 0) + 1
    bad = e.state === :builds && !builds || e.state === :fails && builds
    global wrong += bad
    println(bad ? "DIFFERS " : "        ", rpad(e.verdict.method.name, 14), rpad(e.state, 10), builds ? "builds   " : "does not ", first(replace(TW.Bounds.ahead_reason(e), r"\s+" => " "), 220), builds ? "" : string("  | ", first(a.why, 160)))
end
println("(state, the whole entry builds) => entries: ", sort!(collect(tab); by = string)); println("differ: ", wrong)
