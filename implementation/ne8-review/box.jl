using TraitWorld, RBox
const B=TraitWorld.Bounds
sh(r)=for v in r.verdicts; println(v.method.name," ",v.sig," ",v.verdict," rt ",v.rt," ",[string(f.kind," ",f.what) for f in v.faults], " record ",[(x.kind,x.sig) for x in v.record]); end
sh(B.check_bounds(RBox))
module D
using TraitWorld, RBox
@enforce_fully_typed @trait_module
export d
d(x::RBox.M)::Int = e(x)
end
sh(B.check_bounds(D))
println(try D.d(RBox.M(1)) catch e; first(sprint(showerror,e),80) end)
