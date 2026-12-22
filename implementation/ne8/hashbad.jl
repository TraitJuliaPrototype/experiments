# ne8: what the check reads of `hash` at an open value with a package's `hash` that returns a String (KHashBad)
using TraitWorld, KP, KHashBad
const B = TraitWorld.Bounds
m = only(methods(KP.hashed))
r = B.check_bounds(KP; ms = [m], root = KP)
println(r.verdicts[1].verdict, " rt ", r.verdicts[1].rt, "; rows ", [(x.kind, x.sig) for x in r.verdicts[1].record], "; residuals ", [string(f.what) for f in r.verdicts[1].residuals])
sig = Tuple{typeof(hash), S} where S
l = B.lookup(sig, 60, Base.get_world_counter()); println("methods ", length(l), ": ", [(x.method.sig) for x in l if x isa Core.MethodMatch])
for (k, v) in B.JRT; occursin("hash", string(k)) && println("JRT ", k, " => ", v[1], ", ", v[2], ", ", length(v[5]), " code"); end
println("max_methods ", Base.Compiler.InferenceParams().max_methods)
