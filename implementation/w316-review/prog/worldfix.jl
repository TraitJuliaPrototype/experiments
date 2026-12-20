# w316-review (E-680): a member whose check fails, then whose method is fixed (`gsz` returns 3): is the use through the
# trait served after the fix? Through a box (`fixedbox`) and, the control, through a method at the set (`viaset`), each
# in a process of its own (`julia worldfix.jl box|set`). The rule (compiler §10.4): "dispatch asks the hook again at its
# next miss, since a later declaration or method can make the check pass".
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FX{P}; x::P; end
gsz(w::FX) = 1.5
@implement Grow FX{P} where {P}
fixedbox(n) = gsz(Dynamic{Grow}(FX(n)))
viaset_(x::Grow) = gsz(x)
viaset(n) = viaset_(FX(n))
run1(f, x) = try repr(Base.invokelatest(f, x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 90) end
answer(T) = let r = get(TraitWorld._CHECKED, (T, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
f = ARGS[1] == "box" ? fixedbox : viaset
r1 = run1(f, 3)
@eval gsz(w::FX) = 3
r2 = run1(f, 3)
r3 = run1(f, 4)
println("worldfix: ", ARGS[1], ": before ", r1, "; after the fix: ", r2, "; again: ", r3, "; the answer at FX{Int64}: ", answer(FX{Int64}))
