# Gate for compiler C-31's threads part (§10.4): code that rests on a member whose check is pending in the compile
# queue, or in progress, runs on no thread before the check ends; a failed check ends that code in every world. Thread 1
# compiles code at a member whose check is slow and fails; thread 2 reaches the same code while that check is in
# progress. Both raise the check's error. Two shapes, each in a child process with one thread and with three:
# - closures spawned at top level (each spawn defines a method, so the tasks run in older worlds than the failure's);
# - one function whose inferred result is a constant (its instance is callable as soon as it is inferred: the entry
#   of a constant return), run by two tasks in the same world.
# The gate installs its own hook.
const PRELUDE = raw"""
using Traits
struct CheckFailed70 <: Exception; T; end
const STARTED = Threads.Atomic{Bool}(false)
function hook70(@nospecialize(T), @nospecialize(X))
    if T === W70{Float64}
        STARTED[] = true
        sleep(1.0)                                   # a slow check, in progress
        throw(CheckFailed70(T))
    end
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook70)
@trait Sized70
struct W70{P}; x::P; end
sz70(w::W70) = 1
twice70(x::Sized70) = 2 * sz70(x)                    # a method at the set
@implement Sized70 W70{P} where {P}
use70(w) = twice70(w)
"""
const CLOSURES = PRELUDE * raw"""
t1 = Threads.@spawn try use70(W70(1.0)) catch e; e end
for i in 1:300; STARTED[] && break; sleep(0.01); end
t2 = Threads.@spawn try use70(W70(1.0)) catch e; e end   # while the first task's check runs
r1, r2 = fetch(t1), fetch(t2)
print("RESULT ", r1 isa CheckFailed70, " ", r2 isa CheckFailed70, " ", repr(r2))
"""
const CONSTANT = PRELUDE * raw"""
f70() = try use70(W70(1.0)) catch e; e end          # infers to the constant 2 while the member is assumed to pass
mk(f) = (t = Task(f); t.sticky = false; schedule(t); t)
function main70()
    t1 = mk(f70)
    for i in 1:300; STARTED[] && break; sleep(0.01); end
    t2 = mk(f70)                                     # the same world: no method defined between the two
    r1, r2 = fetch(t1), fetch(t2)
    print("RESULT ", r1 isa CheckFailed70, " ", r2 isa CheckFailed70, " ", repr(r2))
end
main70()
"""
proj = dirname(@__DIR__)
for (name, src) in (("closures", CLOSURES), ("a constant", CONSTANT)), nt in (1, 3)
    cmd = `$(Base.julia_cmd()) --startup-file=no -t $nt --project=$proj -e $src`
    out = read(ignorestatus(cmd), String)
    m = match(r"RESULT (\w+) (\w+) (.*)", out)
    @assert m !== nothing "$name, $nt threads: the child ran: $out"
    @assert m[1] == "true" "$name, $nt threads: the first task raises the check's error: $out"
    @assert m[2] == "true" "$name, $nt threads: the second task, reaching the code while the check runs, raises it too: $out"
end
println("n70_member_threads: OK")
