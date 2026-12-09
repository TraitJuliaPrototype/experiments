using Traits
struct CheckFailed70 <: Exception; T; end
const STARTED = Threads.Atomic{Bool}(false)
const CALLS = Threads.Atomic{Int}(0)
function hook70(@nospecialize(T), @nospecialize(X))
    if T === W70{Float64}
        Threads.atomic_add!(CALLS, 1)
        STARTED[] = true
        sleep(1.0)
        throw(CheckFailed70(T))
    end
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook70)
@trait Sized70
struct W70{P}; x::P; end
sz70(w::W70) = 1
twice70(x::Sized70) = 2 * sz70(x)
@implement Sized70 W70{P} where {P}
use70(w) = twice70(w)
f() = try use70(W70(Base.inferencebarrier(1.0))) catch e; e end
which = ARGS[1]
r = which == "call" ? f() : which == "async" ? fetch(@async f()) : which == "spawn" ? fetch(Threads.@spawn f()) :
    which == "task" ? (t = Task(f); schedule(t); fetch(t)) : error()
println(which, ": ", repr(r), " calls ", CALLS[])
