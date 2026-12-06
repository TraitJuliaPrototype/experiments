# E-562's follow-up: on a second call with nothing changed, which instances does the kept check infer again, and does
# its comparison of the members find a change? The ODE program's `fully_typed`.
app = abspath(ARGS[1]); include(app)
const TW = TraitWorld; const CC = Base.Compiler
TW.fully_typed(Main.main, (Vector{String},))
keep = only(values(TW._CHECKS_KEPT))
println("after the first call: operation instances ", length(keep.opinsts), ", with notes ", length(keep.results), ", counts ", length(keep.counts))
# every CodeInstance of the owner, through a census of the specializations it reached: count those made in the second call
t0 = time_ns(); TW.fully_typed(Main.main, (Vector{String},)); t = (time_ns() - t0) / 1e6
println("second call ", round(t, digits = 1), " ms")
# instances of the owner that begin after the first call: found by walking the opinsts' callers is incomplete, so the
# compiler's own count: the number of inference frames (typeinf timing)
Base.Compiler.Timings.reset_timings(); Base.Compiler.__set_measure_typeinf(true)
TW.fully_typed(Main.main, (Vector{String},))
Base.Compiler.__set_measure_typeinf(false)
tree = Base.Compiler.Timings._timings[1]
flat = Any[]
function walk(n); for c in n.children; push!(flat, c); walk(c); end; end
walk(tree)
println("third call: inference frames ", length(flat))
byname = Dict{String,Tuple{Int,Float64}}()
for n in flat
    mi = n.mi_info.mi; k = string(mi.def isa Method ? mi.def.name : mi)
    c, s = get(byname, k, (0, 0.0)); byname[k] = (c + 1, s + n.time / 1e6)
end
for (k, (c, s)) in first(sort(collect(byname); by = x -> -x[2][2]), 15)
    println("   ", rpad(k, 40), c, " frames, ", round(s, digits = 1), " ms")
end
