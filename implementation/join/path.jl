# each entry of one module: its verdict by the bounds check, and why.   julia --project=<work> path.jl <module>
using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations
const N = Symbol(ARGS[1])
const M = N in (:TableCore,) ? TraitTables.TableCore : N === :CSVCore ? TraitCSV.CSVCore : N in (:PlotCore, :Backend) ? getglobal(TraitMakie, N) : only(m for m in Base.loaded_modules_array() if nameof(m) === N)
one(s, n) = first(replace(string(s), r"\s+" => " "), n)
sg(v) = v.sig === nothing ? "" : join(string.(Base.unwrap_unionall(v.sig).parameters[2:end]), ", ")
r = Base.invokelatest(check_bounds, M); n(s) = count(v -> v.verdict === s, r.verdicts)
println("MODULE\t$N\tentries $(length(r.verdicts)) pass $(n(:pass)) refused $(n(:refused)) notyet $(n(:notyet))\t$(round(r.seconds, digits = 1)) s\tmode $(TraitWorld._module_mode(M))\tasks $(count(v -> ccall(:jl_method_asks_at_run, Cint, (Any,), v.method) != 0, r.verdicts))")
for v in r.verdicts
    println("V\t$N\t", basename(string(v.method.file)), ":", v.method.line, "\t", v.verdict, "\t", v.method.name, "\t", one(sg(v), 300), "\treturns ", one(v.rt, 120))
    for f in unique(f -> (f.kind, string(f.what), f.line), v.faults)
        println("F\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", one(f.what, 420))
    end
end
