# E-935, E-937: a source file with a module `Statistics`, included as a checked module; every reading of its entries.
#     julia stat.jl <file> 
using TraitWorld
const TW = TraitWorld
file = ARGS[1]
Base.with_logger(() -> include(abspath(file)), Base.CoreLogging.NullLogger())
r = check_bounds(Statistics)
pub = Set(names(Statistics))
sg(v) = v.sig === nothing ? "" : join(string.(Base.unwrap_unionall(v.sig).parameters[2:end]), ", ")
println("entries read ", length(r.verdicts), " pass ", count(v -> v.verdict === :pass, r.verdicts), " refused ", count(v -> v.verdict === :refused, r.verdicts), " notyet ", count(v -> v.verdict === :notyet, r.verdicts))
for v in r.verdicts
    println("V\t", basename(string(v.method.file)), ":", v.method.line, "\t", v.verdict, "\t", v.method.name, "\t", first(sg(v), 300), "\treturns ", first(string(v.rt), 120), "\tobl ", length(v.obligations), " res ", length(v.residuals))
    for f in unique(f -> (f.kind, string(f.what), f.line), v.faults)
        println("F\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", first(string(f.what), 420))
    end
    for f in unique(f -> (f.kind, string(f.what), f.line), v.residuals)
        println("S\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", first(string(f.what), 200))
    end
end
