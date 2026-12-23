# The check at the bound over a module: every reading of its entries, with its faults and residuals.
#     julia check.jl <piece> <file[,file…]> <module path, e.g. A.B>[,<module path>…]
using TraitWorld
const TW = TraitWorld
include("paths.jl")
piece, files, mods = ARGS
for f in split(files, ',')
    try Base.with_logger(() -> include(joinpath(@__DIR__, piece, f)), Base.CoreLogging.NullLogger())
    catch e; println("LOADERROR\t", f, "\t", first(replace(sprint(showerror, e), r"\s+" => " "), 1500)); end
end
one(s, n) = first(replace(string(s), r"\s+" => " "), n)
sg(v) = v.sig === nothing ? "" : join(string.(Base.unwrap_unionall(v.sig).parameters[2:end]), ", ")
for mp in split(mods, ',')
    M = foldl(getglobal, Symbol.(split(mp, '.')); init = Main)
    r = Base.invokelatest(check_bounds, M)
    n(s) = count(v -> v.verdict === s, r.verdicts)
    println("MODULE\t$mp\treadings $(length(r.verdicts)) pass $(n(:pass)) refused $(n(:refused)) notyet $(n(:notyet))\t$(round(r.seconds, digits = 1)) s")
    for v in r.verdicts
        println("V\t", basename(string(v.method.file)), ":", v.method.line, "\t", v.verdict, "\t", v.method.name, "\t", one(sg(v), 300), "\treturns ", one(v.rt, 120))
        for f in unique(f -> (f.kind, string(f.what), f.line), v.faults)
            println("F\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", one(f.what, 420))
        end
        for f in unique(f -> (f.kind, string(f.what), f.line), v.residuals)
            println("S\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", one(f.what, 200))
        end
    end
end
