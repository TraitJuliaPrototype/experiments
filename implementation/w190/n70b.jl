using Traits
struct CheckFailed70 <: Exception; T; end
const STARTED = Threads.Atomic{Bool}(false)
function hook70(@nospecialize(T), @nospecialize(X))
    println("hook ", T, " ", X, " on thread ", Threads.threadid()); flush(stdout)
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
t1 = Threads.@spawn try use70(W70(1.0)) catch e; e end
for i in 1:300; STARTED[] && break; sleep(0.01); end
println("started ", STARTED[]); flush(stdout)
t2 = Threads.@spawn try use70(W70(1.0)) catch e; e end
r1, r2 = fetch(t1), fetch(t2)
println("RESULT ", repr(r1), " ", repr(r2))
