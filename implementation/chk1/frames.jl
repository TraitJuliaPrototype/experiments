# Where a check's work goes (E-960): the frames its pass infers, counted by the outermost of Julia's methods in progress (what the module's
# own code called) and by their own method, and each entry's time by itself, on ODECore.
#     RUNNER=<this> stage.sh cores.sh <label> odecore
using TraitWorld, ODECore, Printf
const B = TraitWorld.Bounds; const CC = Base.Compiler
const TOP = Dict{Any,Int}(); const OWN = Dict{Any,Int}(); const N = Ref(0)
Base.invokelatest(check_bounds, ODECore; ms = B.bounds_entries(ODECore)[1:20])
const M0 = which(B.finish_frame!, Tuple{CC.InferenceState,B.State})
@eval B function finish_frame!(me::CC.InferenceState, st::State)
    $N[] += 1
    m = frame_method(me)
    $OWN[m] = get($OWN, m, 0) + 1
    i = findfirst(x -> x isa CC.InferenceState && julia_frame(st, x), me.callstack)
    t = i === nothing ? nothing : CC.frame_instance(me.callstack[i]).specTypes
    $TOP[t] = get($TOP, t, 0) + 1
    branch_needs_bool!(me, st); tripwire!(me, st); note_frame!(me, st)
end
short(x) = replace(string(x), r"TraitWorld\.StandIns\.Opaque_(\d+)_under_([A-Za-z]{1,10})[A-Za-z0-9]*" => s"S\1_\2", r"TraitWorld\.Opaque\{(\d+)\}" => s"S\1")
function run()
    ms = B.bounds_entries(ODECore); rows = Any[]; B.reset!()
    t0 = time()
    for m in ms
        n = N[]; t = @elapsed r = check_bounds(ODECore; ms = [m])
        push!(rows, (t, N[] - n, m, join([string(v.verdict) for v in r.verdicts], ",")))
    end
    println("total ", time() - t0, " s, frames ", N[])
    for r in first(sort(rows; by = r -> -r[1]), 25); @printf("%7.2f s %6d frames  %s:%d %s\n", r[1], r[2], r[3].name, r[3].line, r[4]); end
    println("--- by the outermost of Julia's"); for (k, n) in first(sort(collect(TOP); by = x -> -x[2]), 40); println(n, "\t", first(short(k), 260)); end
    println("--- by method"); for (k, n) in first(sort(collect(OWN); by = x -> -x[2]), 40); println(n, "\t", first(string(k), 200)); end
end
Base.invokelatest(run)
