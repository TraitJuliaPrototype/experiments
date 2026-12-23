# w352b-review (E-811): a check that waits for another task's compile. The hook, before it answers for one member type,
# spawns a task that compiles something new and waits for it. Rule wanted: it ends. `chkwait.jl <first|queue|again>`: the
# member's first use at dispatch; noted by a compile; a failed member asked again. A watchdog says HANGS after 15 s.
using RP
using RP: FW, GW, nsp
fs(x::RP.Grow, y) = 1
const w = ARGS[1]
const orig = RP.TraitWorld._member_hook
const on = Ref(false)
const n = Ref(0)
plain() = (n[] += 1; f = Core.eval(Main, :($(Symbol(:pf, n[]))(x) = x + 1)); Base.invokelatest(f, 1))
hook(@nospecialize(T), @nospecialize(X)) = (on[] && (T === GW{Symbol} || T === FW{Symbol}) && fetch(Threads.@spawn plain()); orig(T, X))
fs(GW(1), 1); plain(); fetch(Threads.@spawn plain())
ccall(:jl_set_member_hook, Cvoid, (Any,), hook)
hook(GW{Int}, RP.Grow)
if w == "again"; try fs(FW(:a), 1) catch end; end
@noinline q(n) = nsp(GW(n))
on[] = true
t = Threads.@spawn try w == "first" ? fs(GW(:a), 1) : w == "queue" ? Base.invokelatest(q, :a) : fs(FW(:a), 1) catch e; first(sprint(showerror, e), 40) end
r = timedwait(() -> istaskdone(t), 15.0)
println("chkwait: ", w, ": ", r === :ok ? "ends: " * repr(fetch(t)) : "HANGS"); flush(stdout)
r === :ok || ccall(:_exit, Cvoid, (Cint,), 3)
