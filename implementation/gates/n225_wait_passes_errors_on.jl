# Gate n225 (finding 531; compiler §10.4): a task that waits for another task's check passes on what `yield` throws. An interrupt
# inside a `yield` of Base can leave a task half queued: each later `yield` of it throws "schedule: Task not runnable" (plain
# Julia too). The runtime's wait took no notice and asked again for ever, so the check's task, on the same thread, never went on.
# Here the task is put into a queue of its own, which is that state. The call raises Base's error; with the state mended, it
# and the check's task are right.
if get(ENV, "N225", "") != "1"
    p = run(pipeline(addenv(ignorestatus(`$(Base.julia_cmd()) --startup-file=no -t 1,0 --project=$(Base.active_project()) $(@__FILE__)`), "N225" => "1"); stdout, stderr); wait = false)
    timedwait(() -> process_exited(p), 60.0; pollint = 0.2) === :ok || (kill(p, Base.SIGKILL); println("n225: the waiting task hangs"); exit(1))
    exit(p.exitcode)
end
using Traits
include(joinpath(@__DIR__, "util.jl"))
const ENTERED = Ref(false); const GO = Ref(true)
function hook225(@nospecialize(T), @nospecialize(X))
    ENTERED[] = true
    while !GO[]; yield(); end
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook225)
@trait Sized225
struct W225{P}; x::P; end
@noinline twice225(x::Sized225) = 2
@noinline once225(x::Sized225) = 1
@implement Sized225 W225{P} where {P}
raised(f) = try; Base.invokelatest(f); catch e; e; end
fresh225(k) = k + 1
raised(() -> twice225(W225(0x1))) === 2 || fails("n225: a passing member")           # (the hook is compiled)
ENTERED[] = false; GO[] = false
b = @async Base.invokelatest(once225, W225(1.0))
while !ENTERED[]; yield(); end                                                        # the check is under way
q = Base.IntrusiveLinkedList{Task}(); push!(q, current_task())                        # what the interrupted `yield` leaves
r = raised(() -> fresh225(1))
r isa ErrorException && occursin("not runnable", r.msg) || fails("n225: the waiting task: ", r)
Base.list_deletefirst!(q, current_task()); GO[] = true
raised(() -> fresh225(1)) === 2 || fails("n225: the waiting task, mended")
fetch(b) === 1 || fails("n225: the check's task")
println("n225_wait_passes_errors_on: OK")
