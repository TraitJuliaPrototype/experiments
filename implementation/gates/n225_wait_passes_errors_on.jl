# Gate n225 (finding 531; compiler §10.4): a task that waits for another task's check passes on what `yield` throws. An interrupt
# inside a `yield` of Base can leave a task half queued: each later `yield` of it throws "schedule: Task not runnable" (plain
# Julia too). The runtime's wait took no notice and asked again for ever, so the check's task, on the same thread, never went on.
# (1) The task is in its thread's queue, which is that state: the wait takes it out, and the call answers. (2) It is in a queue of
# its own, where nothing may take it out: the call raises Base's error, once; with the state mended, it is right.
# While the check runs, every dispatch and every line at top level waits for it: so what runs in the bad state is one
# function, compiled before, and the check ends by the clock.
if get(ENV, "N225", "") != "1"
    p = run(pipeline(addenv(ignorestatus(`$(Base.julia_cmd()) --startup-file=no -t 1,0 --project=$(Base.active_project()) $(@__FILE__)`), "N225" => "1"); stdout, stderr); wait = false)
    timedwait(() -> process_exited(p), 60.0; pollint = 0.2) === :ok || (kill(p, Base.SIGKILL); println("n225: the waiting task hangs"); exit(1))
    exit(p.exitcode)
end
using Traits
include(joinpath(@__DIR__, "util.jl"))
const ENTERED = Ref(false); const UNTIL = Ref(0.0); const ENDED = Ref(false)
function hook225(@nospecialize(T), @nospecialize(X))
    ENTERED[] = true
    while time() < UNTIL[]; yield(); end
    ENDED[] = true
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook225)
@trait Sized225
struct W225{P}; x::P; end
@noinline twice225(x::Sized225) = 2
@noinline once225(x::Sized225) = 1
@implement Sized225 W225{P} where {P}
fresh225(k) = k + 1
const Q = Base.IntrusiveLinkedList{Task}(); const OUT = Ref{Any}(nothing); const EARLY = Ref(false)
# The call is made with this task in the queue `q`. The first run, with no check under way, compiles all of it
@noinline function drive(q, k::Any)
    while !ENTERED[]; yield(); end
    ct = current_task()
    push!(q, ct)
    try
        OUT[] = Base.invokelatest(fresh225, k)
    catch e
        OUT[] = e
    end
    ct.queue === nothing || Base.list_deletefirst!(q, ct)
    EARLY[] = !ENDED[]
    return nothing
end
const W = Base.workqueue_for(1)
Base.invokelatest(twice225, W225(0x1)) === 2 || fails("n225: a passing member")       # (the hook is compiled)
drive(W, 0x1); drive(Q, 0x2); OUT[] === 0x2 + 1 || fails("n225: with no check under way: ", OUT[])
start(s, x) = (ENTERED[] = false; ENDED[] = false; UNTIL[] = time() + s; @async Base.invokelatest(once225, W225(x)))
b = start(2, 1.0); drive(W, 1)
OUT[] === 2 || fails("n225: (1) the waiting task: ", OUT[])
fetch(b) === 1 || fails("n225: (1) the check's task")
b = start(5, 1f0); drive(Q, 1 // 1)
OUT[] isa ErrorException && occursin("not runnable", OUT[].msg) || fails("n225: (2) the waiting task: ", OUT[])
EARLY[] || fails("n225: (2) the check had ended before the call returned")
Base.invokelatest(fresh225, 1.0) === 2.0 || fails("n225: (2) the waiting task, mended")
fetch(b) === 1 || fails("n225: (2) the check's task")
println("n225_wait_passes_errors_on: OK")
