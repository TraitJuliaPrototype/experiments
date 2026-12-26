# ode.jl (item 5, finding 1038): where `ODEProblem(f, u0, tspan)` and `init` spend their time: the share of samples by leaf (with the runtime's function), and by the statement of each frame that waits
# for a dispatch (a frame of Julia's code whose callee is the runtime's dispatch or type construction).
using OrdinaryDiffEqTsit5, Profile
ode!(d, u, p, t) = (d[1] = -0.5 * u[1]; d[2] = 0.5 * u[1] - 0.1 * u[2]; nothing)
prob() = ODEProblem(ode!, [1.0, 0.0], (0.0, 50.0))
const P = prob(); mk() = (init(P, Tsit5(); reltol = 1e-8, abstol = 1e-8, save_everystep = false); nothing)
best(f) = (f(); b = Inf; t0 = time(); while time() - t0 < 1; b = min(b, @elapsed f()); end; round(1e6b; digits = 2))
println("us: ODEProblem ", best(prob), ", init ", best(mk), "; bytes ", (prob(); @allocated prob()), " ", (mk(); @allocated mk()))
const RT = Set([:ijl_apply_generic, :jl_apply_generic, :ijl_type_intersection_with_env, :ijl_invoke, :jl_f__apply_iterate, :do_apply])
function prof(name, f)
    go(n) = for _ in 1:n; f(); end
    go(10); Profile.init(n = 10^7, delay = 0.0002); Profile.clear(); t0 = time(); @profile while time() - t0 < 4; go(500); end
    data, li = Profile.retrieve(); st = Base.StackTraces.StackFrame[]; leaf = Dict{String,Int}(); wait_ = Dict{String,Int}(); incl = Dict{String,Int}(); tot = 0
    nm(f) = string(f.func, " ", basename(string(f.file)), ":", f.line)
    for (i, ip) in enumerate(data)
        if ip == 0; (isempty(st) || (i > 1 && data[i-1] == 0)) && continue
            if any(f -> f.func === :go, st); tot += 1; j = findfirst(f -> !f.from_c, st)
                k = string(nm(st[j]), st[1].from_c ? "  <- " * string(st[1].func) : ""); leaf[k] = get(leaf, k, 0) + 1
                seen = Set{String}()
                for q in 1:length(st)-1; (st[q].from_c && !st[q+1].from_c) || continue; t = nm(st[q+1]); t in seen && continue; push!(seen, t); wait_[t] = get(wait_, t, 0) + 1; end
                for n in unique!([nm(f) for f in st if !f.from_c]); incl[n] = get(incl, n, 0) + 1; end; end; empty!(st)
        else append!(st, get(li, ip, Base.StackTraces.StackFrame[])); end
    end
    top(d, n) = for (k, v) in first(sort!(collect(d); by = last, rev = true), n); println("  ", rpad(round(100v / tot; digits = 1), 6), k); end
    println("=== ", name, ": ", tot, " samples\nLEAVES"); top(leaf, 22); println("IN THE RUNTIME, with what it calls, below the line"); top(wait_, 30); println("INCLUSIVE"); top(incl, 45)
end
prof("ODEProblem", prob); prof("init", mk)
