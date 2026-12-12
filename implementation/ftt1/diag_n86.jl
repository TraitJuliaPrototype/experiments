# FT-T1: which of Julia's `convert` methods crashes rule 10's judgement against the identity's declaration (gate n86)
using TraitWorld
const TW = TraitWorld
for d in sort(readdir(Sys.STDLIB))
    isfile(joinpath(Sys.STDLIB, d, "src", "$d.jl")) || continue
    try Core.eval(Main, :(import $(Symbol(d)))) catch end
end
ds = ccall(:jl_declared_signatures, Any, (Any,), convert)
for m in methods(convert)
    println(m.sig, " @ ", m.file, ":", m.line); flush(stdout)
    vs = TW._declared_verdicts(m, ds)
    for v in vs; v.kind === :within || println("   ", v.kind, " ", v.rt); end
    flush(stdout)
end
println("done")
