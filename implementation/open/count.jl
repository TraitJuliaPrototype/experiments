# One module's check: per entry the verdict, the kinds of its rows, its rows of kind :residual, its faults.
#     julia --project=<work> count.jl port <module>  |  julia --project=<proj> count.jl comp <package>
using TraitWorld
get(ENV, "PRE", "") == "" || include(ENV["PRE"])
const KIND, NAME = ARGS[1], Symbol(ARGS[2])
if KIND == "port"
    @eval using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations
    const M = NAME === :TableCore ? TraitTables.TableCore : NAME === :CSVCore ? TraitCSV.CSVCore : NAME in (:PlotCore, :Backend) ? getglobal(TraitMakie, NAME) : only(m for m in Base.loaded_modules_array() if nameof(m) === NAME)
else
    const M = Base.require(Main, NAME)
end
one(s, n) = first(replace(string(s), r"\s+" => " "), n)
r = Base.invokelatest(check_bounds, M); n(s) = count(v -> v.verdict === s, r.verdicts)
println("MODULE\t$NAME\tvariant ", get(ENV, "VARIANT", "read"), "\tentries $(length(r.verdicts)) pass $(n(:pass)) refused $(n(:refused)) notyet $(n(:notyet))\t$(round(r.seconds, digits = 1)) s")
for v in r.verdicts
    ks = Dict{Symbol,Int}(); for c in v.record; ks[c.kind] = get(ks, c.kind, 0) + 1; end
    println("V\t$NAME\t", basename(string(v.method.file)), ":", v.method.line, "\t", v.verdict, "\t", v.method.name, "\t", join(["$k=$c" for (k, c) in sort!(collect(ks); by = first)], " "), "\tresiduals ", length(v.residuals), "\t", one(v.method.sig, 400))
    for c in v.record
        c.kind === :residual && c.method.module === v.method.module && println("R\t$NAME\t", v.verdict, "\t", v.method.name, "\t", one(c.sig, 300))
    end
    for f in unique(f -> (f.kind, string(f.what), f.line), v.faults)
        println("F\t$NAME\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", one(f.what, 380))
    end
end
