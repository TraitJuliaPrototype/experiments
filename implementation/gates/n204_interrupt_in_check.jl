# Gate n204 (finding 437; compiler §10.4): an interrupt that arrives while a member's check ends leaves no answer under way. The
# hook fails with an interrupt pending, which the next release of a runtime lock throws: inside the runtime's handler of the
# failure, unless the runtime holds it until the answer is in place and the count lowered. Then another task's first use ends,
# the failing member raises its failure, on that task and here, and a passing one is right.
if Threads.nthreads() < 2
    exit(run(ignorestatus(`$(Base.julia_cmd()) --startup-file=no -t 2,0 --project=$(Base.active_project()) $(@__FILE__)`)).exitcode)
end
using Traits
include(joinpath(@__DIR__, "util.jl")); Base.exit_on_sigint(false)
struct Failed204 <: Exception; end
const ON = Ref(false)
function hook204(@nospecialize(T), @nospecialize(X))
    if ON[]
        ON[] = false
        sigint_at_next_release!()
    end
    T <: W204{<:AbstractFloat} && throw(Failed204())
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook204)
@trait Sized204
struct W204{P}; x::P; end
@noinline twice204(x::Sized204) = 2
@noinline once204(x::Sized204) = 1
@implement Sized204 W204{P} where {P}
use204(p) = once204(W204(p))
raised(f) = try; Base.invokelatest(f); catch e; e; end
elsewhere(() -> 1, "n204: a task"); raised(() -> twice204(W204(Float32(1)))) isa Failed204 || fails("n204: a failing member's use")   # (the hook is compiled)
ON[] = true
interrupted(() -> Base.invokelatest(twice204, W204(1.0))) || fails("n204: the interrupt does not reach the call")
r = elsewhere(() -> use204(1), "n204: after an interrupt in a check, another task's use of a passing member")
r === 1 || fails("n204: after an interrupt in a check, another task's use of a passing member: ", r)
r = elsewhere(() -> use204(1.0), "n204: another task's use of the failing member")
r isa Failed204 || fails("n204: another task's use of the failing member: ", r)
r = raised(() -> Base.invokelatest(twice204, W204(1.0)))
r isa Failed204 || fails("n204: the interrupted use, made again: ", r)
r = raised(() -> use204(Float16(1)))
r isa Failed204 || fails("n204: a fresh failing member on the interrupted task: ", r)
raised(() -> use204('a')) === 1 || fails("n204: a fresh passing member on the interrupted task")
println("n204_interrupt_in_check: OK")
