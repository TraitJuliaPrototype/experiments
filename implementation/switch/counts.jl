# the entries read at one number of elements (`CheckSignature.sampled`): which, and what their verdict is.   julia counts.jl <package or module…>
using TraitWorld
const P = split(ARGS[1], ','); const MS = split(ARGS[2], ',')
for p in P; Base.require(Main, Symbol(p)); end
one(s, n) = first(replace(string(s), r"\s+" => " "), n)
for m in MS
    M = only(x for x in vcat(Base.loaded_modules_array(), [getglobal(y, z) for y in Base.loaded_modules_array() for z in (:TableCore, :CSVCore, :PlotCore, :Backend) if isdefined(y, z) && getglobal(y, z) isa Module && parentmodule(getglobal(y, z)) === y]) if nameof(x) === Symbol(m))
    r = Base.invokelatest(check_bounds, M)
    println("MODULE\t$m\tentries $(length(r.verdicts)) sampled $(count(v -> v.sampled, r.verdicts))")
    for v in r.verdicts; v.sampled && println("S\t", m, "\t", basename(string(v.method.file)), ":", v.method.line, "\t", v.verdict, "\t", one(v.method.sig, 300), "\n\t\tat ", one(v.sig, 300), "\treturns ", one(v.rt, 150)); end
end
