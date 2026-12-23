# Do Julia's own methods lie within the tier's declarations? As gate n86 asks it of Base's: every method of Base, Core and the standard libraries,
# inferred where it meets a declaration, is within its result, or only throws, or is listed.    julia sound.jl
using TraitWorld
const TW = TraitWorld
import LinearAlgebra, SparseArrays, Dates, Random, TOML
include("tier.jl")
julias(m) = TW._julias_own(m.module)
total = Dict{Symbol,Int}()
for (f, M) in unique((f, M) for (_, f, M, _) in DECLS)
    F = getglobal(M, f)
    es = Any[e for e in TW._entries(F) if e[5] === :tier]
    c = Dict{Symbol,Int}()
    for m in methods(F), v in (julias(m) ? TW._declared_verdicts(m, Core.svec(es...)) : [])
        k = v.kind === :wider && v.rt === Union{} ? :throws : v.kind
        c[k] = get(c, k, 0) + 1; total[k] = get(total, k, 0) + 1
        k in (:within, :throws) || println("N\t", f, "\t", k, "\t", first(string(v.rt), 120), " not in ", first(string(v.declared), 80), "\t", first(replace(string(m.sig), r"\s+" => " "), 200), "\t", basename(string(m.file)), ":", m.line)
    end
    println("T\t", f, "\trows ", length(es), "\t", join(["$k $v" for (k, v) in c], ", "))
end
println("all: ", total)
