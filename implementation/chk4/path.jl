# The trait modules of the path from a CSV file to a binary, each entry's verdict and why.   julia --project=<env of path.sh> path.jl
using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations
const ODE = Base.loaded_modules[only(k for k in keys(Base.loaded_modules) if k.name == "ODECore")]
one(s, n) = first(replace(string(s), r"\s+" => " "), n)
sg(v) = v.sig === nothing ? "" : join(string.(Base.unwrap_unionall(v.sig).parameters[2:end]), ", ")
for (name, M) in ("TableCore" => TraitTables.TableCore, "CSVCore" => TraitCSV.CSVCore, "PlotCore" => TraitMakie.PlotCore, "ODECore" => ODE)
    isempty(ARGS) || name in ARGS || continue
    r = Base.invokelatest(check_bounds, M)
    n(s) = count(v -> v.verdict === s, r.verdicts)
    println("MODULE\t$name\tentries $(length(r.verdicts)) pass $(n(:pass)) refused $(n(:refused)) notyet $(n(:notyet))\t$(round(r.seconds, digits = 1)) s")
    for v in r.verdicts
        println("V\t$name\t", basename(string(v.method.file)), ":", v.method.line, "\t", v.verdict, "\t", v.method.name, "\t", one(sg(v), 300), "\treturns ", one(v.rt, 120))
        for f in unique(f -> (f.kind, string(f.what), f.line), v.faults)
            println("F\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", one(f.what, 420))
        end
    end
    flush(stdout)
end
