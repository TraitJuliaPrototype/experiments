# ne5 debugging: row X17's edit through the bounds engine
using TraitWorld
const B = TraitWorld.Bounds
r = (Base.include(Module(), joinpath(@__DIR__, "../../must-refuse/rows/x17_other_constructor.jl")))
include_string(Main, r.package)
println("end: passed ", B.PASSED)
M = Main.MR_PX17
println("reach keys: ", collect(keys(get(TraitWorld._ENTRY_REACH, M, Dict()))) )
include_string(Main, r.after)
v = B.check_bounds(M)
for x in v.verdicts; println(x.method.name, " ", x.verdict, " ", [string(f.what) for f in x.faults]); end
S = TraitWorld.Opaque{1}
g = Tuple{Type{M.Box17{T}}, T} where T
println("methods under the bound: ", Base._methods_by_ftype(g, nothing, 60, Base.get_world_counter(), true, Ref(typemin(UInt)), Ref(typemax(UInt)), Ref{Int32}(0)))
B.TRACE[] = true
B.reset!()
v = B.check_bounds(M)
for x in v.verdicts; println(x.method.name, " ", x.verdict, " ", x.record); end
