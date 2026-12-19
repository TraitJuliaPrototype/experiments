# W-194 (E-622, the pattern): the member queue (compiler §10.4) at a recursion over growing types. A family `GW{P}` is a
# member of `Grow`; its operation's method calls a method at the trait with a member one level deeper, in a branch the
# run never takes. Inference notes each member a call it resolves at the trait rests on; the queue asks the library's
# check for each, and the check infers the member's operations, whose code notes the next member. Each check is an
# inference of its own, so inference's limit on a recursion does not join them: the queue is bounded only by asking
# each (member, trait) once. Prints the members the library checked, after the use and after each further use.
#     julia -t 2 --project=<TraitWorld> p_member.jl
# With two threads, a task on the second prints every 5 s how many members of `Grow` the library has checked and the
# deepest nesting among them, so a queue that does not end shows how it grows.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct GW{P}; x::P; end
const DEEPER = Ref(false)
gtwice(x::Grow) = 2 * gsz(x)                            # a method at the trait
gsz(w::GW) = DEEPER[] ? gtwice(GW(w)) : 1               # the member's operation: a member one level deeper, never run
@implement Grow GW{P} where {P}
use(w) = gtwice(w)
checked() = count(k -> k isa Tuple && k[2] === Grow, keys(TraitWorld._CHECKED))
println("before: ", checked(), " members of Grow checked"); flush(stdout)
function snapshot()
    ks = lock(() -> Any[k[1] for k in keys(TraitWorld._CHECKED) if k isa Tuple && k[2] === Grow], TraitWorld._CHECKED_LOCK)
    return length(ks), isempty(ks) ? 0 : maximum(T -> count("GW{", string(T)), ks)
end
report(t) = (s = snapshot(); println("  after ", t, " s: ", s[1], " members of Grow checked, the deepest GW^", s[2], ", rss ",
                                    Sys.maxrss() ÷ 2^20, " MB"); flush(stdout))
# (compiled before the use: code compiled while a check is in progress on another thread waits for it, compiler §10.4)
report(0)
function watch()
    for t in 5:5:3600
        sleep(5)
        report(t)
    end
end
precompile(watch, ())
# the library's hook, wrapped to print each member it is asked for (Core's printing: nothing to compile while it runs)
const NCHECK = Ref(0)
function tracing_hook(@nospecialize(T), @nospecialize(X))
    NCHECK[] += 1
    NCHECK[] <= 40 || NCHECK[] % 100 == 0 || return TraitWorld._member_hook(T, X)
    Core.println(Core.stdout, "  check ", NCHECK[], ": ", T, " at ", X)
    return TraitWorld._member_hook(T, X)
end
precompile(tracing_hook, (Any, Any))
ccall(:jl_set_member_hook, Cvoid, (Any,), tracing_hook)
Threads.nthreads() > 1 && Threads.@spawn watch()
sleep(0.5)
t = time()
r = use(GW(1))
println("use(GW(1)) = ", r, " after ", round(time() - t, digits = 2), " s; ", checked(), " members of Grow checked, rss ",
        Sys.maxrss() ÷ 2^20, " MB"); flush(stdout)
for k in sort!([string(k[1]) for k in keys(TraitWorld._CHECKED) if k isa Tuple && k[2] === Grow]; by = length)
    println("  ", first(k, 160))
end
println("p_member: done")
