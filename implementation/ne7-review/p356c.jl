# The review of ne7, question 2 (finding 356), in one world as the edit path meets it: each package checked once (its
# signatures made), then one definition (a new world, as a method defined after both modules' ends), then Q's check and
# P's check with no definition between them. P's entry `e1` calls P's internal `p1` (a call no method takes); Q's entry
# calls `P356.p1(1)` (every argument a constant: Julia's own inference of the call under the check's owner).
#     julia --project=<TraitWorld> p356c.jl
using TraitWorld
const B = TraitWorld.Bounds
include_string(Main, """
module P356
using TraitWorld
@trait_module
export e1
p1(x::Int) = (x + "one"; 1)
e1(x::Int)::Int = p1(x)
end
module Q356
using TraitWorld
using ..P356
@trait_module
export q1
q1(x::Int)::Int = P356.p1(1)
end
""")
w() = Int(Base.get_world_counter())
verdict(r) = all(v -> v.verdict === :pass, r.verdicts) ? "PASS" : "REFUSED"
faults(r) = join([string(v.method.name, ": ", v.verdict, [string(" | ", f.kind, ": ", first(string(f.what), 90)) for f in v.faults]...) for v in r.verdicts], "; ")
r = check_bounds(Main.P356); println("warm: P356 in world ", w(), ": ", verdict(r))
r = check_bounds(Main.Q356); println("warm: Q356 in world ", w(), ": ", verdict(r))
Core.eval(Main, :(r356_dummy() = 1)); println("a definition: world ", w())
rq = check_bounds(Main.Q356); wq = w(); println("Q356 in world ", wq, ": ", verdict(rq))
rp = check_bounds(Main.P356); wp = w(); println("P356 in world ", wp, wq == wp ? " (the same world as Q's)" : " (another world)", ": ", verdict(rp), "  ", faults(rp))
println("owners ", sort([k isa Tuple ? (Int(k[1]), string(k[2])) : (Int(k), "") for k in keys(B.OWNER)]))
println("TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`))
exit(0)
