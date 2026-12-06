using Traits
struct CheckFailed70 <: Exception; T; end
const STARTED = Threads.Atomic{Bool}(false)
function hook70(@nospecialize(T), @nospecialize(X))
    println("hook ", T, " ", X, " on thread ", Threads.threadid(), " world ", Base.get_world_counter()); flush(stdout)
    if T === W70{Float64}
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
f70() = try use70(W70(1.0)) catch e; e end
mk(f) = (t = Task(f); t.sticky = false; schedule(t); t)
waitstart() = (for i in 1:300; STARTED[] && break; sleep(0.01); end)
function main70()
    t1 = mk(f70); waitstart()
    println("started ", STARTED[], " world ", Base.get_world_counter()); flush(stdout)
    t2 = mk(f70)
    r1, r2 = fetch(t1), fetch(t2)
    println("RESULT ", repr(r1), " ", repr(r2))
end
main70()
