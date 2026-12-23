# Do Julia's own methods lie within the tier's declarations? As gate n86 asks it of Base's: every method of Base, Core and the standard libraries,
# inferred where it meets a declaration, is within its result, or only throws, or is listed. Each function by itself: only its own rows are entered,
# so that no other row of the tier helps the answer.    julia sound.jl <function, or a type for a constructor's rows>
using TraitWorld
const TW = TraitWorld
import LinearAlgebra, SparseArrays, Dates, Random, TOML
ENV["TIER"] = "off"; include("tier.jl")
name = Symbol(ARGS[1])
julias(m) = TW._julias_own(m.module)
rows = [(M, ex) for (_, f, M, ex) in DECLS if f === name]
for (M, ex) in rows; Core.eval(M, declare_expr(M, ex)); end
ctor = [c for c in CTORS if nameof(c[2]) === name]
foreach(enter_ctor!, ctor)
F = isempty(rows) ? ctor[1][2] : getglobal(rows[1][1], name)
es = Any[e for e in TW._entries(F) if e[5] === :tier]
println("T0\t", name, "\trows written ", length(rows) + length(ctor), "\tentered ", length(es), "\tmethods ", count(julias, methods(F)))
c = Dict{Symbol,Int}()
for m in methods(F)
    julias(m) || continue
    vs = try TW._declared_verdicts(m, Core.svec(es...)) catch e; println("N\t", name, "\tharness\t", first(sprint(showerror, e), 200), "\t", m.sig); continue end
    for v in vs
        k = v.kind === :wider && v.rt === Union{} ? :throws : v.kind
        c[k] = get(c, k, 0) + 1
        k in (:within, :throws) || println("N\t", name, "\t", k, "\t", first(string(v.rt), 120), " not in ", first(string(v.declared), 80), "\t", first(replace(string(m.sig), r"\s+" => " "), 200), "\t", basename(string(m.file)), ":", m.line)
        flush(stdout)
    end
end
println("T\t", name, "\trows ", length(es), "\t", join(["$k $v" for (k, v) in c], ", "))
