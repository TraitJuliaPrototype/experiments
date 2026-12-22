# w352b-review (E-785), one task: as left.jl, with no inference between the check's end and the use: `mark` is compiled
# before (at another member), and the statements run interpreted. Rule: FW's use raises, on every call.
using TraitWorld
using RP: FW, nsp, GW
@trait Early begin
    eop(x::Early)::Int
end
@noinline g(n) = nsp(FW(n))::Int
g3(n) = g(n) + 1                               # (a caller of g, inferred by the check as well)
struct E2; end; eop(::E2) = 1; @implement Early E2
struct E{P}; x::P; end
@noinline eop(e::E) = g3(e.x)
@implement Early E{P} where {P}
mark(@nospecialize(x::Early)) = 0
use(@nospecialize(x::Early)) = eop(x)
const w = ARGS[1]
const res = Any[nothing, nothing, nothing]
mark(E2()); mark(E2()); use(E2()); use(E2())
const e1 = E(1); const F = w == "g" ? g : w == "g3" ? g3 : w == "use" ? use : eop
const arg = w in ("g", "g3") ? 1 : e1
res[3] = 0; res[3] = nothing
if w != "use"; res[1] = mark(e1); end
try; res[2] = F(arg); catch err; res[2] = err; end
try; res[3] = F(arg); catch err; res[3] = err; end
s(x) = x isa Exception ? "raised " * first(replace(sprint(showerror, x), '\n' => ' '), 60) : repr(x)
println("left2: ", w, ": check's call ", res[1], "; the use: ", s(res[2]), res[2] isa Exception ? "" : "   WRONG", "; again: ", s(res[3]), res[3] isa Exception ? "" : "   WRONG")
