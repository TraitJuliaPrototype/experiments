# w352b, one task: code inferred by no compile, whose answer is a constant that rests on a failing member's use, then called
# from an interpreted statement, so that no compile (and no drain of the queue) comes between. `refl.jl <ways>`: by
# reflection (`Base.return_types`), and by a check whose ask ran in a finalizer. Rule: every call raises.
using TraitWorld
using RP: FW, nsp
@trait Early begin
    eop(x::Early)::Int
end
@noinline g1(n) = nsp(FW((n, 1)))
@noinline g3(n) = nsp(FW((n, 3)))
struct E2; end; eop(::E2) = 1; @implement Early E2
struct E{P}; x::P; end
eop(e::E) = (g3(e.x); 1)
@implement Early E{P} where {P}
mark(@nospecialize(x::Early)) = 0
mutable struct Fin; x::Int; end
const res = Any[nothing, nothing, nothing, nothing]
s(x) = x isa Exception ? "raised" : repr(x) * " WRONG"
mark(E2()); mark(E2())
const e1 = E(1)
const fz = Fin(1)
const ran = Ref(false)
finalizer(_ -> (mark(e1); ran[] = true; nothing), fz)
Base.return_types(g1, (Int,))
try; res[1] = g1(1); catch err; res[1] = err; end
try; res[2] = g1(1); catch err; res[2] = err; end
finalize(fz)
try; res[3] = g3(1); catch err; res[3] = err; end
try; res[4] = g3(1); catch err; res[4] = err; end
println("refl: after reflection: ", s(res[1]), ", again ", s(res[2]), " | after a check in a finalizer (ran ", ran[], "): ", s(res[3]), ", again ", s(res[4]))
