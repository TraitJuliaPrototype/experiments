# where a warm check's time goes: warm.jl <TableCore.jl> tablecore|odecore
using TraitWorld, Profile
const B = TraitWorld.Bounds
M = ARGS[2] == "tablecore" ? (include(ARGS[1]); TableCore) : (@eval(using ODECore); ODECore)
go() = (B.reset!(); Base.invokelatest(B.check_bounds, M; take = false))
go(); go()
for i in 1:3; println("warm ", round(1000 * @elapsed(go()); digits = 1), " ms"); end
Profile.init(n = 10^7, delay = 0.0005); Profile.clear(); @profile for i in 1:5; go(); end
data, lidict = Profile.retrieve()
Profile.print(IOContext(stdout, :displaysize => (10^4, 200)); format = :flat, sortedby = :count, mincount = 40, noisefloor = 0)
