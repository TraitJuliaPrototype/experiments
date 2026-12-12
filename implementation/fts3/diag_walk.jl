# FT-S3 after the review (§5): why ODECore's walk grows with the stop. Warm, in one session: the check once to warm up,
# then each setting: both stops on; the compiler's stop off and the walk's on; both off. The walk's instances timed.
using TraitWorld, ODECore
const TW = TraitWorld
const WALK = Any[]
function TW._walk_instance(@nospecialize(T), mfix::Union{Nothing,Core.MethodMatch,Method}, root::Module, rd::TW._WalkReadings, world::UInt)
    t = time_ns()
    r = invoke(TW._walk_instance, Tuple{Any,Any,Module,TW._WalkReadings,UInt}, T, mfix, root, rd, world)
    push!(WALK, (T, mfix, (time_ns() - t) * 1e-9))
    return r
end
println("diag walk: julia ", Base.GIT_VERSION_INFO.commit_short, "; node ", gethostname(), "; load ", strip(read("/proc/loadavg", String)))
TW.check_fully_typed(ODECore; own = true)
for (name, m, mcc) in (("both on", true, true), ("compiler's stop off, walk's on", true, false), ("both off", false, true), ("both on, again", true, true))
    empty!(WALK); TW._MODULAR[] = m; TW._MODULAR_CC[] = mcc
    t = @elapsed r = TW.check_fully_typed(ODECore; own = true)
    println(rpad(name, 34), " check ", round(t; digits = 1), " s; walked ", length(WALK), " instances, ", round(sum(x -> x[3], WALK; init = 0.0); digits = 1),
            " s; not fully typed ", count(c -> !isempty(c.faults), r.methods))
end
