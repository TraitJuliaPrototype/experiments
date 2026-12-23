# w352b-review (E-785), one task: left2.jl where the code the check inferred is a constant (the failing member's 1.5 folded):
# Julia runs such code with no compile, so no drain precedes it. The check of E passes; `g` uses the failing member FW, whose
# note the check's inference left in the queue. Rule: g raises, on every call. `left3.jl <call|pre|task>`
using TraitWorld
using RP: FW, nsp, GW
@trait Early begin
    eop(x::Early)::Int
end
@noinline g(n) = nsp(FW(n))
struct E2; end; eop(::E2) = 1; @implement Early E2
struct E{P}; x::P; end
eop(e::E) = (g(e.x); 1)
@implement Early E{P} where {P}
mark(@nospecialize(x::Early)) = 0
const w = ARGS[1]
const res = Any[nothing, nothing, nothing]
mark(E2()); mark(E2())
const e1 = E(1)
res[1] = mark(e1)                 # E's check at its first use, at dispatch
try; res[2] = g(1); catch err; res[2] = err; end
try; res[3] = g(1); catch err; res[3] = err; end
s(x) = x isa Exception ? "raised " * first(replace(sprint(showerror, x), '\n' => ' '), 60) : repr(x)
ci = Base.method_instance(g, (Int,)).cache
println("left3: the check's call ", res[1], "; the use: ", s(res[2]), res[2] isa Exception ? "" : "   WRONG", "; again: ", s(res[3]), res[3] isa Exception ? "" : "   WRONG", "; g's code infers ", ci.rettype, " const ", isdefined(ci, :rettype_const) ? ci.rettype_const : "-")
