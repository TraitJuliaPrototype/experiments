# m391 (E-846): w352b-review (E-788): interrupts, and the counts after them, read without a probe build. As w352b's intr.jl: SIGINT
# every few ms while the main task evaluates failing uses; then the counts, then blocks on this task, then the same on another
# thread's task within a limit. `julia -t 3 intr2.jl <seconds> <gap ms>`
using RP
using RP: run1, nsp, nspf, nspg, FW, GW
Base.exit_on_sigint(false)
const _SO = ENV["IP_SO"]; const _OFF = parse.(UInt, split(ENV["IP_OFF"], ","); base = 16); const _B = UInt(cglobal(:jl_signal_pending)) - _OFF[4]
# (checks running, asks, notes, this task's depth, leases and code locks of its thread), read by intpoint.so and nm's offsets: no probe build
function st()
    o = zeros(Int64, 6); ccall((:ip_state, _SO), Cvoid, (Ptr{Int64},), o); p = unsafe_load(Ptr{Ptr{Cvoid}}(_B + _OFF[7]))
    return [Int(unsafe_load(Ptr{Int32}(_B + _OFF[5]))), Int(unsafe_load(Ptr{Int32}(_B + _OFF[6]))), p == C_NULL ? 0 : length(unsafe_pointer_to_objref(p)::Vector{Any}) ÷ 3, Int(o[1]), Int(o[3])]
end
const names = "(checks running, asks, notes, depth, leases)"
const F = joinpath(tempdir(), "w352r-intr-$(getpid())"); const SECS = parse(Float64, ARGS[1]); const GAP = parse(Float64, ARGS[2])
fs(x::RP.Grow, y) = 1
rs(k) = [(k += 1; Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; (run1(nspf, Val($k)), run1(nspg, Val($k))); end))) for _ in 1:20]
bad(v) = count(r -> !(startswith(r[1], "raised Impl") && r[2] == "2"), v)
st(); bad(rs(5000))
const G = F * ".go"
const c = run(pipeline(`bash -c "while [ ! -e $(G) ]; do sleep 0.05; done; while kill -0 $(getpid()) 2>/dev/null && [ ! -e $(F) ]; do kill -INT $(getpid()); sleep $(GAP/1000); done"`); wait = false)
n = 0; hit = 0; wrong = 0; forced = 0; wr = Any[]
one(n) = isodd(n) ? Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspf, Val($n)); end)) : run1(x -> Base.invokelatest(fs, x, 1), FW(Val(n)))
# only the uses are open to an interrupt; several quick ones are forced through elsewhere too: the outer `try`
function go(secs)
    global n, hit, wrong
    while time() - T0[] < secs
        try
            n += 1
            r = Base.reenable_sigint(() -> Base.invokelatest(one, n))
            startswith(r, "raised") || (wrong += 1; push!(wr, (n, r)))
        catch e
            hit += 1
        end
    end
end
const T0 = Ref(time())
function main(secs)
    while true; try; go(secs); return; catch; global forced += 1; end; end
end
one(4001); one(4002); main(-1.0); T0[] = time()
Base.disable_sigint() do
    touch(G); main(SECS)
    while true; try; touch(F); break; catch; end; end
    while true; try; t = time(); while time() - t < 0.5; end; break; catch; end; end
end
while true; try; wait(c); sleep(0.2); break; catch; end; end
println("intr2: ", n, " uses, interrupted ", hit, ", wrong ", wrong, " ", first(wr, 3), ", forced elsewhere ", forced, "; counts after ", st(), " ", names); flush(stdout)
t = Threads.@spawn bad(rs(10^6)); t1 = time(); while !istaskdone(t) && time() - t1 < 20; sleep(0.1); end
println("intr2: another task: ", istaskdone(t) ? "wrong $(fetch(t)) of 20 in $(round(time() - t1; digits = 1)) s" : "NOT DONE in 20 s", "; counts ", st()); flush(stdout)
a = bad(rs(10^7)); println("intr2: this task: wrong ", a, " of 20; counts ", st()); flush(stdout)
ccall(:_exit, Cvoid, (Cint,), 0)
