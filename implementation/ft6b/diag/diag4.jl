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
const ONE70 = Ref(1)
sz70(w::W70) = ONE70[]
twice70(x::Sized70) = 2 * sz70(x)
@implement Sized70 W70{P} where {P}
use70(w) = twice70(w)
t1 = Threads.@spawn try use70(W70(1.0)) catch e; e end
for i in 1:300; STARTED[] && break; sleep(0.01); end
t2 = Threads.@spawn try use70(W70(1.0)) catch e; e end
r1, r2 = fetch(t1), fetch(t2)
println("RESULT ", r1 isa CheckFailed70, " ", r2 isa CheckFailed70, " ", repr(r2), " calls ", CALLS[])
