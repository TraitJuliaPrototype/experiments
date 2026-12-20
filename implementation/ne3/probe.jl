# ne3 (E-656): the library's image with the bounds check's workload. In a fresh process, the library loaded from its image:
# (1) what Julia invalidates at the library's load and at a package's load after it, of the check's code (the Bounds
# module's methods, or any instance whose types hold the check's interpreter); (2) the workload module's verdicts and the
# kinds of its calls (the paths the workload reaches); (3) the first call's compile time, at the workload's module and at
# a core.
#     julia --project=<env with TraitWorld> probe.jl [<package> <module>]
inv = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
t_load = @elapsed using TraitWorld
const B = TraitWorld.Bounds
n_lib = length(inv)
pkg = length(ARGS) >= 2 ? ARGS[1] : nothing
t_pkg = pkg === nothing ? 0.0 : @elapsed @eval using $(Symbol(pkg))
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
println("probe.jl: julia ", Base.GIT_VERSION_INFO.commit_short, "; TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`),
        "; node ", gethostname(), "; load ", strip(read("/proc/loadavg", String)))
println("load: TraitWorld ", round(t_load; digits = 2), " s", pkg === nothing ? "" : string(", ", pkg, " ", round(t_pkg; digits = 2), " s"))
# the check's code: a method of the Bounds module, or an instance whose types name its interpreter or state
ischeck(x) = x isa Core.MethodInstance && ((x.def isa Method && x.def.module === B) ||
    occursin(r"Bounds\.(BoundsInterp|BoundsMT|State)", string(x.specTypes)))
function report(inv, from, to, what)
    n = 0; nc = 0; seen = Set{String}()
    for i in from:to
        x = inv[i]
        x isa Core.MethodInstance || continue
        n += 1
        if ischeck(x)
            nc += 1
            s = string(x)
            s in seen || (push!(seen, s); length(seen) <= 15 && println("    invalidated: ", first(s, 220)))
        end
    end
    println("invalidations at ", what, ": ", n, " instances, of the check's code ", nc)
end
report(inv, 1, n_lib, "the library's load")
report(inv, n_lib + 1, length(inv), pkg === nothing ? "nothing after" : string(pkg, "'s load"))
# the workload's module: its verdicts and the kinds of its calls
W = TraitWorld.BoundsWorkload
ms = TraitWorld._workload_entries()
t = @timed B.check_bounds(W; ms, root = W)
r = t.value
println("workload module, first call: ", round(t.time; digits = 2), " s, of which compiling ", round(t.compile_time; digits = 2),
        " s (recompiling ", round(t.recompile_time; digits = 2), ")")
for v in r.verdicts
    println("  ", rpad(v.method.name, 14), " ", rpad(v.verdict, 8), " calls: ", join(sort(unique(string(c.kind) for c in v.record)), ","),
            isempty(v.faults) ? "" : string("; faults: ", join((string(f.kind, ": ", first(string(f.what), 90)) for f in v.faults), " | ")),
            isempty(v.residuals) ? "" : string("; residuals ", length(v.residuals)), isempty(v.obligations) ? "" : string("; obligations ", length(v.obligations)))
end
t2 = @timed B.check_bounds(W; ms, root = W)
println("workload module, second call (the verdict cache): ", round(t2.time * 1000; digits = 2), " ms, compiling ", round(t2.compile_time; digits = 2), " s")
if pkg !== nothing
    M = getfield(getfield(Main, Symbol(pkg)), Symbol(ARGS[2]))
    for k in 1:2
        tc = @timed B.check_bounds(M)
        v = tc.value.verdicts
        println("core ", ARGS[2], " call ", k, ": ", round(tc.time; digits = 2), " s, of which compiling ", round(tc.compile_time; digits = 2),
                " s (recompiling ", round(tc.recompile_time; digits = 2), "); ", length(v), " entries, pass ", count(x -> x.verdict === :pass, v),
                ", refused ", count(x -> x.verdict === :refused, v), ", other ", count(x -> x.verdict ∉ (:pass, :refused), v))
    end
end
