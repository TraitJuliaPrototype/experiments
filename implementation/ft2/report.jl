# The library's own report on a package (FT-2's control against E-569):
#     julia --project=env-<label> report.jl <label> <module path>
# Writes logs/report-<label>.txt: check_fully_typed's report, then its counts by rule.
using TraitWorld
label, modpath = ARGS[1], ARGS[2]
top = Symbol(split(modpath, ".")[1])
t0 = time()
@eval using $top
M = Core.eval(Main, Meta.parse(modpath))::Module
tl = time() - t0
r = check_fully_typed(M)
out = joinpath(@__DIR__, "logs", "report-$label.txt")
open(out, "w") do io
    println(io, "julia ", Base.GIT_VERSION_INFO.commit_short, "; TraitWorld ", pkgdir(TraitWorld), " ",
            readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`), "; ", modpath, "; node ", gethostname(),
            "; load ", strip(read("/proc/loadavg", String)), "; loaded in ", round(tl; digits = 1), " s, checked in ",
            round(time() - t0 - tl; digits = 1), " s")
    rule(n) = count(f -> f.rule == n, r.faults)
    println(io, "rule 5: ", rule(5), "; rule 6: ", rule(6), "; rule 8: ", rule(8), "; rule 12: ", rule(12),
            "; exempt (untyped default constructors): ", length(r.exempt))
    nprop = count(f -> f.rule == 5 && startswith(f.fix, "write"), r.faults)
    println(io, "rule 5's fix-it: proposed ", nprop, ", refused ", rule(5) - nprop)
    vs = [(c, v) for c in r.methods for v in c.vars if v.kind in (:open, :under, :place)]
    nf = count(((c, v),) -> get(c.verdicts, v.k, :none) === :fault, vs)
    println(io, "rule 7: entries ", length(r.methods), ", with no check signature ", count(c -> c.sig === nothing, r.methods),
            ", not fully typed at it ", count(c -> c.sig !== nothing && !isfullytyped(c), r.methods),
            "; open variables ", length(vs), " (at a place ", count(((c, v),) -> v.kind === :place, vs), "), neither bounded nor parametric ", nf)
    kinds = Dict{Symbol,Int}()
    for c in r.methods, f in c.faults; kinds[f.kind] = get(kinds, f.kind, 0) + 1; end
    println(io, "   faults by kind: ", join(["$k $v" for (k, v) in sort!(collect(kinds); by = x -> -x[2])], ", "))
    println(io, "   type tests narrowed: ", sum(c -> length(c.narrowed), r.methods; init = 0),
            "; listed in code followed elsewhere (rests on): ", sum(c -> length(c.rests_on), r.methods; init = 0),
            "; of them generated functions: ", sum(c -> count(x -> occursin("generated", x), c.rests_on), r.methods; init = 0),
            ", _declared_fields: ", sum(c -> count(x -> occursin("_declared_fields", x), c.rests_on), r.methods; init = 0))
    println(io)
    show(io, MIME"text/plain"(), r)
    println(io)
end
print(first(read(out, String), 3000))
