# w198 (W-198, E-640; open issue 314): a method at Base's `Equatable` and at `BoolLike` called with Base's pattern
# members and with concrete members, with the library loaded (LOAD_LIBRARY=1) and without it (plain Julia's result).
const LIB = get(ENV, "LOAD_LIBRARY", "1") == "1"
LIB && using TraitWorld
f(x::Base.Equatable) = x == x
g(x::Base.Equatable, y::Base.Equatable) = x == y
h(x::Base.BoolLike) = !x
for v in (1, 1 // 2, big(1) // 2, true // false, 1 + 2im, Complex(1 // 2, 3 // 4), Complex(big(1.5), 2.0), 1.5, "a", :s, nothing)
    r = try
        string(f(v))
    catch e
        "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 300)
    end
    println("probe: f(", repr(v), ") with the library ", LIB ? "loaded" : "not loaded", ": ", r)
end
for (a, b) in ((1 // 2, 2 // 4), (1 + 2im, 1 + 2im), (1 // 2, 0.5))
    r = try string(g(a, b)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 300) end
    println("probe: g(", repr(a), ", ", repr(b), ") with the library ", LIB ? "loaded" : "not loaded", ": ", r)
end
for v in (true, missing)
    r = try string(h(v)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 300) end
    println("probe: h(", repr(v), ") with the library ", LIB ? "loaded" : "not loaded", ": ", r)
end
