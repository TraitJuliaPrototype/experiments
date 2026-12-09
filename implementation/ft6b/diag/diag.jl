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
mode = ARGS[1]
x = mode == "barrier" ? Base.inferencebarrier(1.0) : 1.0
r1 = try use70(W70(x)) catch e; e end
println("single task: ", repr(r1), " hook calls ", CALLS[])
r2 = try use70(W70(x)) catch e; e end
println("again: ", repr(r2), " hook calls ", CALLS[])
r3 = try twice70(W70(2.0)) catch e; e end
println("twice70 direct: ", repr(r3), " hook calls ", CALLS[])
