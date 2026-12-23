# m391 (E-846): w352b-review (E-788): single interrupts, each awaited inside the program's own `try`, while the main task makes a failing use;
# then failing and passing blocks on ANOTHER task, which must end. (w352b's intr.jl checks on the interrupted task only: that task
# counts as inside a check where its entry leaked, and never waits.) `julia -t 3 intr3.jl <interrupts> <longest delay ms> [state]`
using RP
using RP: run1, nsp, nspf, nspg, FW, GW
Base.exit_on_sigint(false)
const S = length(ARGS) > 2; const N = parse(Int, ARGS[1]); const DMAX = parse(Float64, ARGS[2])
const _SO = ENV["IP_SO"]; const _OFF = parse.(UInt, split(ENV["IP_OFF"], ","); base = 16); const _B = UInt(cglobal(:jl_signal_pending)) - _OFF[4]
# (checks running, asks, notes, this task's depth, leases and code locks of its thread), read by intpoint.so and nm's offsets: no probe build
function st()
    S || return Int[]
    o = zeros(Int64, 6); ccall((:ip_state, _SO), Cvoid, (Ptr{Int64},), o); p = unsafe_load(Ptr{Ptr{Cvoid}}(_B + _OFF[7]))
    return [Int(unsafe_load(Ptr{Int32}(_B + _OFF[5]))), Int(unsafe_load(Ptr{Int32}(_B + _OFF[6]))), p == C_NULL ? 0 : length(unsafe_pointer_to_objref(p)::Vector{Any}) ÷ 3, Int(o[1]), Int(o[3])]
end
rs(k) = [(k += 1; Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; (run1(nspf, Val($k)), run1(nspg, Val($k))); end))) for _ in 1:20]
bad(v) = count(r -> !(startswith(r[1], "raised Impl") && r[2] == "2"), v)
const CTL = get(ENV, "IP_CTL", "") # controls: "none" no interrupt; "global" the last task's globals exist before it starts (finding 494)
occursin("global", CTL) && (global t = nothing; global t1 = 0.0)
const DELAY = parse(Int, get(ENV, "IP_DELAY", "0"))
which(v) = (bad(v), [i => x for (i, x) in enumerate(v) if bad([x]) > 0])
kill(d) = occursin("none", CTL) ? nothing : (t = time_ns(); while time_ns() - t < d * 1e6; end; ccall(:kill, Cint, (Cint, Cint), getpid(), 2))
spin() = (t = time_ns(); while time_ns() - t < 30 * 10^6; GC.safepoint(); ccall(:jl_cpu_pause, Cvoid, ()); end) # (an inner `catch` may have taken it)
fs(x::RP.Grow, y) = 1
function one(k, d)
    try
        Threads.@spawn kill($d)
        r = isodd(k) ? Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspf, Val($k)); end)) : run1(x -> Base.invokelatest(fs, x, 1), FW(Val(k)))
        spin(); false
    catch e
        return e isa InterruptException
    end
end
st(); which(rs(5000)); one(10^5, 0.0); one(10^5 + 1, 0.0); hits = 0; first_leak = 0
for k in 1:N
    global hits += one(k, DMAX * ((k * 0.6180339887) % 1.0))
    S && first_leak == 0 && (s = st(); (s[1] > 0 || s[2] > 0) && (global first_leak = k; println("intr3: first leak of the count at interrupt ", k, ": ", s)))
end
println("intr3: ", N, " interrupts, taken ", hits, S ? "; counts after (checks running, asks, notes, depth, leases) $(st())" : ""); flush(stdout)
t = Threads.@spawn which(rs(10^6))
ccall(:usleep, Cint, (Cuint,), DELAY) # (µs from the task's start to the new global `t1`: IP_DELAY)
t1 = time();  while !istaskdone(t) && time() - t1 < 25; ccall(:usleep, Cint, (Cuint,), 10000); GC.safepoint(); end
println("intr3: another task: ", istaskdone(t) ? "ends in $(round(time() - t1; digits = 1)) s, wrong $(fetch(t)[1]) of 20 $(fetch(t)[2])" : "DOES NOT END in 25 s"); flush(stdout)
v = rs(10^7); println("intr3: this task: wrong ", bad(v), " of 20", [string(" ", i, ": ", x) for (i, x) in enumerate(v) if bad([x]) > 0]...); flush(stdout)
ccall(:_exit, Cvoid, (Cint,), 0)
