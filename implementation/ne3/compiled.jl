# ne3: what a core's first bounds check compiles in a fresh process, and what it invalidates. The library and the package
# loaded from their images; then the first `check_bounds(M)` under `@trace_compile` (each method compiled, with its time, to
# stderr) and with Julia's invalidation log on; the world before and after. Then the compiled statements summed by the
# module of the function compiled, and the invalidation log's causes (a method defined, a membership, a cache's entry).
#     julia --project=<env> compiled.jl <package> <module> <trace file>
pkg, modname, tracefile = ARGS
using TraitWorld, InteractiveUtils
@eval using $(Symbol(pkg))
M = getfield(getfield(Main, Symbol(pkg)), Symbol(modname))
const B = TraitWorld.Bounds
println("compiled.jl ", modname, ": julia ", Base.GIT_VERSION_INFO.commit_short, "; TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`),
        "; node ", gethostname(), "; load ", strip(read("/proc/loadavg", String)))
w0 = Base.get_world_counter()
inv = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
t = open(tracefile, "w") do io
    redirect_stderr(io) do
        @timed @trace_compile B.check_bounds(M)
    end
end
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
w1 = Base.get_world_counter()
println("call 1: ", round(t.time; digits = 2), " s, compiling ", round(t.compile_time; digits = 2), " s, recompiling ", round(t.recompile_time; digits = 2),
        " s; worlds ", w0, " to ", w1, " (", w1 - w0, " new)")
# the trace: `#= <ms> ms =# precompile(Tuple{typeof(f), ...})`, with `# recompile` where the method was compiled before
lines = filter(l -> occursin("precompile(", l), readlines(tracefile))
bymod = Dict{String,Tuple{Int,Float64}}(); byfn = Dict{String,Tuple{Int,Float64}}()
tot = 0.0; nre = 0
for l in lines
    m = match(r"#=\s*([0-9.]+)\s*ms\s*=#\s*precompile\(Tuple\{(?:typeof\()?([^,})]+)", l)
    m === nothing && continue
    ms = parse(Float64, m.captures[1]); f = m.captures[2]
    global tot += ms; occursin("recompile", l) && (global nre += 1)
    mod = occursin('.', f) ? join(split(f, '.')[1:end-1], '.') : "Main"
    a = get(bymod, mod, (0, 0.0)); bymod[mod] = (a[1] + 1, a[2] + ms)
    b = get(byfn, f, (0, 0.0)); byfn[f] = (b[1] + 1, b[2] + ms)
end
println("compiled: ", length(lines), " statements, ", round(tot / 1000; digits = 2), " s in all, ", nre, " marked recompile")
println("by module (statements, s):")
for (k, v) in sort(collect(bymod); by = x -> -x[2][2])[1:min(15, end)]
    println("  ", rpad(k, 50), " ", lpad(v[1], 5), "  ", round(v[2] / 1000; digits = 2))
end
println("by function (statements, s), the first 40:")
for (k, v) in sort(collect(byfn); by = x -> -x[2][2])[1:min(40, end)]
    println("  ", rpad(first(k, 70), 70), " ", lpad(v[1], 5), "  ", round(v[2] / 1000; digits = 3))
end
# the invalidation log: instances, then their cause (a Method with a tag, or a signature with a tag)
println("invalidation log: ", length(inv), " entries")
causes = Dict{String,Int}()
let n = 0
    for (i, x) in enumerate(inv)
        if x isa String
            c = i > 1 ? inv[i - 1] : nothing
            k = string(x, ": ", first(string(c isa Core.MethodInstance ? c.def : c), 160))
            causes[k] = get(causes, k, 0) + 1
        end
    end
end
for (k, v) in sort(collect(causes); by = x -> -x[2])[1:min(30, end)]
    println("  ", lpad(v, 5), "  ", k)
end
nmi = count(x -> x isa Core.MethodInstance, inv)
println("instances in the log: ", nmi)
