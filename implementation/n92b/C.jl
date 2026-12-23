
using Traits
const MODE = ENV["N92B_MODE"]
const NT = Threads.nthreads()
const LOG = Any[]
const ENTERED = Threads.Atomic{Bool}(false)      # (the waiting thread reads this, not LOG, which another thread grows)
struct CheckFailed92b <: Exception; T; end
const OTHER = Ref{Task}()
needs_inference() = (push!(LOG, :other_ran); f = eval(:(x -> x + 17)); Base.invokelatest(f, 1); push!(LOG, :other_compiled); nothing)
function hook92b(@nospecialize(T), @nospecialize(X))
    a = Threads.threadid()
    push!(LOG, :hook_enter); ENTERED[] = true
    if NT == 1
        isassigned(OTHER) && !istaskstarted(OTHER[]) && schedule(OTHER[])
        yield()
    else
        for i in 1:400
            sleep(0.001); Threads.threadid() != a && break
        end
    end
    push!(LOG, Threads.threadid() == a ? :hook_leave : :hook_leave_moved)
    MODE == "fail" && throw(CheckFailed92b(T))
    return nothing
end
try hook92b(Int, Int) catch end; empty!(LOG); ENTERED[] = false          # compiled before it is installed
ccall(:jl_set_member_hook, Cvoid, (Any,), hook92b)
@trait Sized92b
struct W92b{P}; x::P; end
sz92b(w::W92b) = 1
twice92b(x::Sized92b) = 2 * sz92b(x)
@implement Sized92b W92b{P} where {P}
@generated function gen92b(::Type{T}) where {T}
    push!(LOG, :expansion)
    n = Base.invokelatest(twice92b, W92b(1))           # dispatch at an unchecked member, in the expansion
    push!(LOG, :expansion_done)
    return :(push!(LOG, :code_runs); $n)
end
Base.@assume_effects :foldable thrice92b(x::Sized92b) = 3 * sz92b(x)
k92b() = thrice92b(W92b(1))                            # inference evaluates the call: a constant
busy(t) = (t0 = time(); while time() - t0 < t; end; nothing)
busy(0.0)
case() = MODE == "yield" ? gen92b(Int) :
         MODE == "fail" ? (try gen92b(Int) catch e; e end) :
         k92b()
OTHER[] = Task(needs_inference)
r = if NT == 1
    case()
else
    # the expanding task starts on thread 2 (thread 1 spins); once the hook sleeps, thread 2 gets a busy task and
    # thread 1 waits, so the task resumes on thread 1 (the review's probe 1 (c))
    t = Threads.@spawn case()
    t1 = time(); while !ENTERED[] && time() - t1 < 20; end
    u = Threads.@spawn busy(0.3)
    busy(0.05)
    fetch(t)
end
istaskstarted(OTHER[]) && wait(OTHER[])
s = Threads.Atomic{Int}(0)
Threads.@threads for i in 1:64
    f = eval(:(x -> x + $i)); Base.invokelatest(f, 1); Threads.atomic_add!(s, 1)
end
pos(x) = something(findfirst(==(x), LOG), 0)
leave = max(pos(:hook_leave), pos(:hook_leave_moved))
ok, why = if MODE == "yield"
    (r == 2 && pos(:hook_enter) > pos(:expansion_done) > 0 && 0 < leave < pos(:code_runs),
     "the check runs after the expansion and before the code, which returns 2")
elseif MODE == "fail"
    r2 = try gen92b(Int) catch e; e end
    (r isa CheckFailed92b && r2 isa CheckFailed92b && pos(:code_runs) == 0 && pos(:hook_enter) > 0,
     "the call raises the check's error, twice, and the generated code never runs")
else
    (r == 3 && pos(:hook_enter) > 0, "the call returns 3 and its check ran")
end
NT == 1 && (ok &= pos(:other_compiled) > 0)
println("RESULT ", ok && s[] == 64, " ", why, "; fresh compiles ", s[], "; r = ", repr(r), "; log ", LOG)
flush(stdout)          # (the flush at exit can be lost where another thread runs: finding 530)
