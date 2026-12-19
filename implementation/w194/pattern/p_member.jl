# W-194 (E-622, the pattern): the member queue (compiler §10.4) at a recursion over growing types. A family `GW{P}` is a
# member of `Grow`; its operation's method calls a method at the trait with a member one level deeper, in a branch the
# run never takes. Inference notes each member a call it resolves at the trait rests on; the queue asks the library's
# check for each, and the check infers the member's operations, whose code notes the next member. Each check is an
# inference of its own, so inference's limit on a recursion does not join them: the queue is bounded only by asking
# each (member, trait) once. Prints the members the library checked, after the use and after each further use.
#     julia --project=<TraitWorld> p_member.jl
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
t = time()
r = use(GW(1))
println("use(GW(1)) = ", r, " after ", round(time() - t, digits = 2), " s; ", checked(), " members of Grow checked, rss ",
        Sys.maxrss() ÷ 2^20, " MB"); flush(stdout)
for k in sort!([string(k[1]) for k in keys(TraitWorld._CHECKED) if k isa Tuple && k[2] === Grow]; by = length)
    println("  ", first(k, 160))
end
println("p_member: done")
