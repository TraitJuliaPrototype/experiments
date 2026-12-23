# The replay (E-860): every method in the method table through every reading of a signature.
#     julia sweep.jl <out file> <share i/n> [package ...]
# One line per method and reading that is not the plain "nothing here" answer would hide a change, so all are written:
# method <tab> reading <tab> answer. summary.jl compares two of them.
using TraitWorld
const OUT, SHARE = ARGS[1], parse.(Int, split(ARGS[2], '/'))
const t0 = time()
for p in ARGS[3:end]
    try Core.eval(Main, :(import $(Symbol(p)))) catch e; println("package $p not loaded: ", first(sprint(showerror, e), 200)) end
end
include("analyses.jl")
ms = Method[]
Base.visit(m -> (m isa Method && push!(ms, m); nothing), Core.methodtable)
key(m) = replace(string(m.module, "\t", m.name, " ", basename(string(m.file)), ":", m.line, " ", m.sig), '\n' => ' ')
sort!(ms; by = m -> (string(m.module), string(m.name), string(m.file), m.line, string(m.sig)))
println("methods: ", length(ms), ", modules: ", length(unique(m.module for m in ms)), ", packages: ", length(Base.loaded_modules), ", loaded in ", round(time() - t0; digits = 1), " s")
mine = [m for (i, m) in enumerate(ms) if i % SHARE[2] == SHARE[1]]
redirect_stderr(devnull)          # the hook's reports about packages' methods, asked again here, are no answers
n = 0
open(OUT, "w") do io
    for m in mine
        # a chained variable: one whose bound is, or names, another
        s = m.sig; vs = TypeVar[]; while s isa UnionAll; push!(vs, s.var); s = s.body; end
        c = any(v -> v.ub isa TypeVar || v.lb isa TypeVar, vs) ? "direct" :
            any(v -> Base.has_free_typevars(v.ub) || Base.has_free_typevars(v.lb), vs) ? "named" : any(v -> v.lb !== Union{}, vs) ? "lower" : "-"
        k = key(m)
        for (name, f) in ANALYSES
            println(io, k, "\t", c, "\t", name, "\t", first(answer(f, m), 600))
            global n += 1
        end
    end
end
println("read: ", length(mine), " methods, ", n, " answers, ", round(time() - t0; digits = 1), " s")
