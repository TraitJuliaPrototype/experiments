# Finding 384: ODECore checked again and again in a session, the check's code and verdicts emptied and a full collection
# before each.   julia --project=env crash.jl <n> <gc: full|none|off> [def]     (def: a method defined before each check, a new world)
using TraitWorld, ODECore
const B = TraitWorld.Bounds
const N = parse(Int, ARGS[1]); const HOW = ARGS[2]
ms = TraitWorld.package_entries(ODECore)
check_bounds(ODECore; ms)
HOW == "off" && GC.enable(false)
for i in 1:N
    (get(ARGS, 3, "") == "defonly") || B.reset!(); HOW == "full" && GC.gc()
    length(ARGS) > 2 && Core.eval(Main, :($(Symbol(:zz, i))() = 1))
    Base.invokelatest(check_bounds, ODECore; ms)
    print(i, " ")
end
println("done"); exit(0)
