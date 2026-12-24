# check.jl <package…> : the bounds check of each package's entries, every one that does not pass with its faults; then the assumptions.
using TraitWorld
const TW = TraitWorld
one(s, n) = first(replace(string(s), r"\s+" => " "), n)
sg(v) = v.sig === nothing ? "" : join(string.(Base.unwrap_unionall(v.sig).parameters[2:end]), ", ")
const TAB = Any[]
for p in ARGS
    M = try Base.require(Main, Symbol(p)) catch e; println("LOADERROR\t", p, "\t", one(sprint(showerror, e), 3000)); continue end
    r = Base.invokelatest(check_bounds, M)
    n(s) = count(v -> v.verdict === s, r.verdicts)
    for v in r.verdicts
        if v.verdict !== :pass || get(ENV, "ALL", "") == "1"
            println("V\t", basename(string(v.method.file)), ":", v.method.line, "\t", v.verdict, "\t", v.method.name, "\t", one(sg(v), 260), "\treturns ", one(v.rt, 120))
        end
        for f in unique(f -> (f.kind, string(f.what), f.line), v.faults)
            println("   F\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", one(f.what, 420))
        end
        get(ENV, "ALL", "") == "1" && for f in unique(f -> (f.kind, string(f.what), f.line), v.residuals)
            println("   S\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", one(f.what, 200))
        end
    end
    A = Base.invokelatest(assumptions, M; own = true)
    println("MODULE\t$p\tentries $(length(r.verdicts)) pass $(n(:pass)) refused $(n(:refused)) notyet $(n(:notyet))\tassumptions $(length(A)) of $(length(unique(first(split(a.site.text, '(')) for a in A))) functions\tmode $(TW._module_mode(M))\t$(round(r.seconds; digits = 1)) s")
    for a in A; println("A\t", a.site.line, "\t", a.site.text, "\tin ", a.method.name); end
end
