for (X, x) in ((Base.FloatLike, 2.5), (Base.IntegerLike, 5)), (n, f) in (("abs2", abs2), ("^2", a -> a^2), ("max", a -> max(a, a)), ("<", a -> a < a), ("+1", a -> a + 1), ("/2", a -> a / 2), ("one", one), ("clamp", a -> clamp(a, zero(a), one(a))))
    println(nameof(X), " ", n, ": ", try sprint(show, f(Core.Dynamic{X}(x))) catch e; first(sprint(showerror, e), 80) end)
end
