# Gate n228 (finding 532; compiler §10.4): tasks that wait for a member's check let the check's task run, wherever it is queued.
# A waiting task calls `yield` in a loop. In a task that stays on its thread (`@async`, or one inside reflection's inference),
# `yield` takes that thread's own tasks first, the waiting one among them, and never looks at the threads' shared queue. With such a
# task on every thread, a check whose task slept once was never resumed: no interrupt is needed. Here two threads, each with one.
if get(ENV, "N228", "") != "1"
    p = run(pipeline(addenv(ignorestatus(`$(Base.julia_cmd()) --startup-file=no -t 2,0 --project=$(Base.active_project()) $(@__FILE__)`), "N228" => "1"); stdout, stderr); wait = false)
    timedwait(() -> process_exited(p), 60.0; pollint = 0.2) === :ok || (kill(p, Base.SIGKILL); println("n228: the waiting tasks hang"); exit(1))
    exit(p.exitcode)
end
using Traits
include(joinpath(@__DIR__, "util.jl"))
const ENTERED = Ref(false)
function hook(@nospecialize(T), @nospecialize(X))
    ENTERED[] = true
    for _ in 1:20; sleep(0.01); end
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook)
@trait Sized2
struct W2{P}; x::P; end
@noinline twice(x::Sized2) = 2
@noinline once(x::Sized2) = 1
@implement Sized2 W2{P} where {P}
fresh(k) = k + 1; fresh(k, j) = k + j
Base.invokelatest(twice, W2(0x1)); ENTERED[] = false
t2 = Task(() -> (while !ENTERED[]; sleep(0.001); end; Base.invokelatest(fresh, 1, 1.5))); t2.sticky = true
ccall(:jl_set_task_tid, Cint, (Any, Cint), t2, 1)                                       # (it stays on the second thread)
b = Threads.@spawn(Base.invokelatest(once, W2(1.0)))                                    # the check, in the shared queue after its sleep
schedule(t2)
while !ENTERED[]; sleep(0.001); end    # (`sleep`, not `yield`: with a loop of `yield` on each thread the check's task might never begin, in plain Julia too)
Base.invokelatest(fresh, 1) === 2 || fails("n228: the first thread's call")
fetch(b) === 1 || fails("n228: the check's task")
fetch(t2) === 2.5 || fails("n228: the second thread's call")
println("n228_wait_runs_shared_queue: OK")
