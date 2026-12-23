# Gate (compiler §10.4; finding 494): a member whose check fails is used in a top-level block and in a function, while
# another task defines methods and globals. Each definition moves the world, some during the block's inference; the
# failed check then has to end the code of every caller, also of one that is no longer valid in the latest world. No use
# may return the value the member's check refuses. Fails on `next` 0086605708.
#     julia --project=<TraitWorld> n220_world_moves_in_inference.jl          (it runs itself again with four threads)
# project: TraitWorld
if Threads.nthreads(:default) < 4
    exit(success(pipeline(`$(Base.julia_cmd()) -t 4,0 --startup-file=no $(@__FILE__)`; stdout, stderr)) ? 0 : 1)
end
using TraitWorld
@trait G220 begin
    size220(x::G220)::Int
end
struct Bad220{P}; x::P; end
size220(::Bad220) = 1.5
@implement G220 Bad220{P} where {P}
struct Good220{P}; x::P; end
size220(::Good220) = 2
@implement G220 Good220{P} where {P}
use(@nospecialize(x::G220)) = size220(x)
bad(n) = use(Bad220(n)); good(n) = use(Good220(n))
try1(f, x) = try f(x) catch e; typeof(e).name.name end
fun(v) = (try1(bad, v), try1(good, v))
block(k) = Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; (try1(bad, Val($k)), try1(good, Val($k))); end))
const WANT = (:ImplementError, 2)
@assert block(1) == WANT && Base.invokelatest(fun, Val(2)) == WANT
const stop = Threads.Atomic{Bool}(false)
function definer(n = 0)
    while !stop[]
        n += 1
        n % 2 == 0 ? Core.eval(Main, :(other220(::Val{$n}) = $n)) : Core.eval(Main, :($(Symbol(:g220_, n)) = $n))
        t = time(); while time() - t < 0.004; GC.safepoint(); end
    end
    return n
end
d = Threads.@spawn definer()
seen = Dict{Any,Int}(); uses = 0; t0 = time()
while time() - t0 < 8
    global uses += 1
    for r in (block(10 * uses), Base.invokelatest(fun, Val(10 * uses + 1)))
        r == WANT || (seen[r] = get(seen, r, 0) + 1)
    end
end
stop[] = true; worlds = fetch(d)
println(uses, " blocks and functions, ", worlds, " definitions beside them; wrong: ", isempty(seen) ? "none" : seen)
@assert uses > 20 && worlds > 200
isempty(seen) || error("n220: a use returned what its member's check refuses")
println("n220_world_moves_in_inference: OK")
