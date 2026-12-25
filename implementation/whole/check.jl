# the three modules' verdicts by the check in use, each entry that does not pass with its faults.   check.jl [module…]
using TraitWorld, TraitTables, TraitCSV, TraitMakie
const MODS = Any[TraitTables.TableCore, TraitCSV.CSVCore, TraitMakie.PlotCore]
isdefined(TraitMakie, :Backend) && push!(MODS, TraitMakie.Backend)
# ALSO=<package>: TraitArrayTools too, which that package loads
haskey(ENV, "ALSO") && (Base.require(Main, Symbol(ENV["ALSO"])); push!(MODS, only(m for m in Base.loaded_modules_array() if nameof(m) === :TraitArrayTools)))
one(s, n) = first(replace(string(s), r"\s+" => " "), n)
sg(v) = v.sig === nothing ? "" : join(string.(Base.unwrap_unionall(v.sig).parameters[2:end]), ", ")
for M in MODS
    @eval const $(Symbol(:asked_, nameof(M))) = true          # a world of its own for each module's check (finding 907)
    isempty(ARGS) || string(nameof(M)) in ARGS || continue
    if isdefined(TraitWorld, :Bounds)
        r = Base.invokelatest(check_bounds, M); n(s) = count(v -> v.verdict === s, r.verdicts)
        println("MODULE\t$(nameof(M))\tentries $(length(r.verdicts)) pass $(n(:pass)) refused $(n(:refused)) notyet $(n(:notyet))\t$(round(r.seconds, digits = 1)) s")
        for v in r.verdicts
            v.verdict === :pass && isempty(v.residuals) && continue
            println("V\t", basename(string(v.method.file)), ":", v.method.line, "\t", v.verdict, "\t", v.method.name, "\t", one(sg(v), 300), "\treturns ", one(v.rt, 120))
            for f in unique(f -> (f.kind, string(f.what), f.line), [v.faults; v.residuals])
                println("F\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", one(f.what, 500))
            end
        end
    else
        t = time(); r = Base.invokelatest(TraitWorld.check_fully_typed, M; own = true)
        println("MODULE\t$(nameof(M))\tentries $(length(r.methods)) fully typed $(isfullytyped(r))\t$(round(time() - t, digits = 1)) s")
        show(stdout, MIME"text/plain"(), r); println()
    end
    flush(stdout)
end
