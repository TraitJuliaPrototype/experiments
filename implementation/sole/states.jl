# what the build's question says of each entry of a module that passes: `:fails` rows with the call. julia states.jl <module>   (ports: --project=<work>; comp: its own)
using TraitWorld
for p in (:TraitTables, :TraitCSV, :TraitMakie, :TraitDifferentialEquations)
    Base.find_package(string(p)) === nothing || (@eval using $p)
end
const N = Symbol(ARGS[1]); const B = TraitWorld.Bounds
Base.find_package(string(N)) === nothing || try Base.require(Main, N) catch; end
const T = N in (:TableCore,) ? TraitTables.TableCore : N === :CSVCore ? TraitCSV.CSVCore : N in (:PlotCore, :Backend) ? getglobal(TraitMakie, N) : only(m for m in Base.loaded_modules_array() if nameof(m) === N)
r = Base.invokelatest(builds_ahead, T); n(s) = count(e -> e.state === s, r.entries)
println("STATES\t$N\t", join(("$s $(n(s))" for s in (:builds, :unbacked, :fails, :notyet, :refused)), "  "), "\tcheck $(round(r.check_seconds; digits = 2)) s, asked $(r.asked) in $(round(r.ask_seconds; digits = 2)) s")
for e in r.entries; e.state in (:builds, :unbacked) || println(e.state === :fails ? "FAILS" : "OTHER", "\t$N\t", B.entry_name(e.verdict.method), "\t", e.state, " ", first(replace(B.ahead_reason(e), r"\s+" => " "), 500)); end
for e in r.entries, f in e.verdict.residuals; f.kind === :lacks && println("LACKS\t$N\t", B.entry_name(e.verdict.method), "\t", first(replace(string(f.what), r"\s+" => " "), 300)); end
