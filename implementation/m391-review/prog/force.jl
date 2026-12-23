# m391-review (E-871): quick Ctrl-C's (5 in 50 ms: Julia forces the interrupt) while this task waits to infer because another thread infers;
# then failing members used on this task.      julia -t 2,1 force.jl [once] [plain]
const PLAIN = "plain" in ARGS      # no traits: what plain Julia does
@static if !PLAIN
    @eval using RP
    @eval using RP: run1, nspf, nspg, FW
    @eval fs(x::RP.Grow, y) = 1
end
include("heavy.jl"); Base.exit_on_sigint(false)
blk(k) = Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspf, Val($k)); end))
fun(k) = run1(x -> Base.invokelatest(fs, x, 1), FW(Val(k)))
const SO = ENV["RV_SO"]; depth() = Int(ccall((:rv_depth, SO), Int64, ()))
PLAIN || (blk(1); fun(1); run1(nspg, Val(1))); depth(); const P = "once" in ARGS ? 1 : 5
g(::Val{k}, x) where {k} = x + k
const started = Threads.Atomic{Bool}(false)
kill() = ccall(:kill, Cint, (Cint, Cint), getpid(), 2)
sender() = (while !started[]; GC.safepoint(); end; ccall(:usleep, Cint, (Cuint,), 500000); for _ in 1:P; kill(); ccall(:usleep, Cint, (Cuint,), 10000); end)
snd = Task(sender); snd.sticky = true; ccall(:jl_set_task_tid, Cint, (Any, Cint), snd, 1)
h = Task(() -> Base.invokelatest(heavy, 1)); h.sticky = true; ccall(:jl_set_task_tid, Cint, (Any, Cint), h, 2)
f() = try; Base.invokelatest(g, Val(7), 1); "its value"; catch e; string(typeof(e)); end
w() = try; f(); catch e; "outside " * string(typeof(e)); end
const LATE = Threads.Atomic{Int}(0)       # interrupts that came after the call
hold(f) = while true; try; return f(); catch e; e isa InterruptException || rethrow(); Threads.atomic_add!(LATE, 1); end; end
spin(s) = (t = time(); while time() - t < s; GC.safepoint(); end)
ends(t) = while !istaskdone(t); GC.safepoint(); end
again(k) = PLAIN ? (Core.eval(Main, :((x -> x + $k)(1))) == k + 1 ? "raised Impl" : "wrong") : k % 2 == 0 ? blk(k) : fun(k)
for a in ((w, ()), (spin, (Float64,)), (ends, (Task,))); precompile(a...); end
hold(() -> 1); hold(() -> spin(0.01)); again(8); again(9); time()
const T = zeros(3); const RES = Ref{Any}("no result")
function main()
    schedule(snd); schedule(h); spin(0.3); T[1] = time(); started[] = true
    hold(() -> (RES[] = w())); T[2] = time(); hold(() -> spin(1.0)); T[3] = depth() & 0b1110
    hold(() -> ends(h)); hold(() -> ends(snd))
end
Base.invokelatest(main)
v = [again(k) for k in 11:30]
println("force x", P, ": the call ", RES[], " after ", round(T[2] - T[1]; digits = 2), " s; late ", LATE[], "; depth ", Int(T[3]) >> 1, "; wrong ", count(!startswith("raised Impl"), v), " of 20 ", first(v, 1)); ccall(:_exit, Cvoid, (Cint,), 0)
