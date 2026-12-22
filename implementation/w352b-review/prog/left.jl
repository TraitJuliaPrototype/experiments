# w352b-review (E-785), one task: a check at dispatch drains its own pair's notes only. The first use of member E (of Early) at
# dispatch makes the library infer E's operation, which calls `g`, which uses the failing member FW of Grow; that inference
# drains nothing. Rule: FW's use raises, on the first call and after. Arguments: a way, below.
using TraitWorld
using RP: FW, nsp, GW
@trait Early begin
    eop(x::Early)::Int
end
sh(f) = try repr(f()) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 60) end
g(n) = nsp(FW(n))::Int                         # what the check's inference reaches: resolved, noted, FW fails
struct E{P}; x::P; end
eop(e::E) = g(e.x)
@implement Early E{P} where {P}
mark(@nospecialize(x::Early)) = 0              # a method at the set that calls nothing
w = ARGS[1]
if w == "eop"            # E's check at `mark`, then its operation at the member itself: no set in eop(::E)'s signature
    warm = sh(() -> mark(E(1))); r = sh(() -> Base.invokelatest(eop, E(1)))
elseif w == "g"
    warm = sh(() -> mark(E(1))); r = sh(() -> Base.invokelatest(g, 1))
elseif w == "interp"     # at top level, interpreted: no inference between the check and the call
    warm = try repr(mark(E(1))) catch e; "raised" end
    r = try repr(g(1)) catch e; "raised " * first(sprint(showerror, e), 40) end
elseif w == "same"       # one call: `use` compiled ahead of the check (at another member), the operation reached at E
    use(@nospecialize(x::Early)) = eop(x)
    struct E2; end; eop(::E2) = 1; @implement Early E2
    warm = sh(() -> Base.invokelatest(use, E2())); r = sh(() -> Base.invokelatest(use, E(1)))
end
println("left: ", w, ": warm ", warm, "; the use: ", r, startswith(r, "raised") ? "" : "   WRONG", "; again: ", sh(() -> Base.invokelatest(g, 1)))
