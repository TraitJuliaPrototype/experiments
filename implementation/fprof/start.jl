# start.jl (finding 1038): the start of a typed solve (`ODEProblem` and `init`, in place): samples by leaf and by function; and the first call of `solve` with
# tolerances: what it compiles is in the file of --trace-compile (start.sh).   ARGS[1]: first | init
using OrdinaryDiffEqTsit5, Profile
ode!(d, u, p, t) = (d[1] = -0.5 * u[1]; d[2] = 0.5 * u[1] - 0.1 * u[2]; nothing)
prob() = ODEProblem(ode!, [1.0, 0.0], (0.0, 50.0))
mk(p) = (init(p, Tsit5(); reltol = 1e-8, abstol = 1e-8, save_everystep = false); nothing)
if ARGS[1] == "first"
    a = @timed solve(prob(), Tsit5(); reltol = 1e-8, abstol = 1e-8)
    println("first solve ", round(1e3a.time), " ms, compiling ", round(1e3a.compile_time), ", again ", round(1e3a.recompile_time)); exit()
end
const P = prob()
best(f) = (f(); b = Inf; t0 = time(); while time() - t0 < 1; b = min(b, @elapsed f()); end; round(1e6b; digits = 2))
println("us: ODEProblem ", best(prob), ", init ", best(() -> mk(P)), "; bytes ", (prob(); @allocated prob()), " ", (mk(P); @allocated mk(P)))
go(n) = for _ in 1:n; mk(prob()); end
go(10); Profile.init(n = 10^7, delay = 0.0005); Profile.clear(); t0 = time(); @profile while time() - t0 < 6; go(1000); end
data, lidict = Profile.retrieve(); leaf = Dict{String,Int}(); incl = Dict{String,Int}(); total = 0
let stack = Base.StackTraces.StackFrame[]
    name(f) = string(f.func, " ", basename(string(f.file)), ":", f.line)
    for (i, ip) in enumerate(data)
        if ip == 0
            i > 1 && data[i-1] == 0 && continue
            isempty(stack) && continue
            global total += 1; leaf[name(stack[1])] = get(leaf, name(stack[1]), 0) + 1
            for n in unique!([name(f) for f in stack if !f.from_c]); incl[n] = get(incl, n, 0) + 1; end
            empty!(stack)
        else append!(stack, get(lidict, ip, Base.StackTraces.StackFrame[])); end
    end
end
top(d, n) = for (k, v) in first(sort!(collect(d); by = last, rev = true), n); println("  ", rpad(round(100v / total; digits = 1), 6), k); end
println("LEAVES, % of ", total, " samples"); top(leaf, 25); println("INCLUSIVE"); top(incl, 60)
