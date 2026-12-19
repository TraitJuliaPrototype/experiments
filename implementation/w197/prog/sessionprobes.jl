# w197 (W-197, E-635): two probes in a session.
# - Base's pattern member at Base's `Equatable`: a method at the set called with a `Rational` (`Rational{S}` a member of
#   `Equatable` by Base's declaration), against an `Int` and a `Complex`; with the library loaded (LOAD_LIBRARY=1) and
#   without it.
# - the library's `__init__` run again (LOAD_LIBRARY=1): the load callbacks and error hints it installs, before and after.
const LIB = get(ENV, "LOAD_LIBRARY", "1") == "1"
LIB && using TraitWorld
f(x::Base.Equatable) = x == x
for v in (1, 1 // 2, big(1) // 2, Complex(1, 2), 1.5)
    r = try
        string(f(v))
    catch e
        "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 300)
    end
    println("probe: f(", repr(v), ") with the library ", LIB ? "loaded" : "not loaded", ": ", r)
end
if LIB
    cb() = count(g -> parentmodule(g) === TraitWorld, Base.package_callbacks)
    ofl(x) = try parentmodule(x) === TraitWorld catch; false end
    hints() = sum(l -> count(p -> ofl(p.second), l), values(Base.Experimental._hint_handlers); init = 0)
    println("probe: before __init__ again: callbacks ", cb(), ", hints ", hints())
    TraitWorld.__init__()
    println("probe: after __init__ again: callbacks ", cb(), ", hints ", hints())
end
