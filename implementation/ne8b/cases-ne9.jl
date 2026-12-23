# ne9: the cases on constants (packages Y…, mkpkgs-ne9.py), included by probe.jl: a kept verdict that rests on Julia's result at a
# constant the caller knows, and a change that only that result reaches
YB(T) = "d(h::$T)::Int = h.x > 9 ? e(h) : 1"
YR = "d(r::Rq, x::Int)::Int = x > 9 ? e(r, x) : 1"
LOW = "YPl.low(x::Int) = \"s\""
for (P, body, chg) in (("Y1", YB("N1"), LOW), ("Y2", YB("N2"), "YPl.k2(x::Int) = \"s\""), ("Y3", YB("N3"), "@eval YPl kp(x::Int) = low2(x)\n@eval YPl low2(x::String) = 1"),
                       ("Y4", YB("N4"), "YPl.TBL[] = \"s\""), ("Y5", YB("N5"), LOW), ("Y6", YB("N6"), LOW),
                       ("Y7", YR, "Base.delete_method(which(convert, Tuple{Type{T1}, Int}))"), ("Y8", YR, "Base.delete_method(which(convert, Tuple{Type{T1}, Int}))"),
                       ("Y9", YB("N1"), "@eval Y9 const I = 2"), ("Y10", YB("N7"), "@eval YPl const FLD = :s"), ("Y11", YB("N1"), LOW), ("Y12", YB("N1"), LOW),
                       ("Y13", YB("N1"), "YPl.low1(x::Int) = YPl.bad1(x)"), ("Y14", YB("N1"), "YPl.low1(x::Int) = YPl.bad1(x)"), ("Y15", YB("N9"), "YPl.low1(x::Int) = YPl.bad1(x)"))
    c(P, "$P, YPl", [Symbol(P)], chg, "$P, YPl", body); c("none-$P", "$P, YPl", [Symbol(P)], ["", ""], "$P, YPl", body)
    c("$(P)two", "$P, YPl", [Symbol(P)], ["", chg], "$P, YPl", body)
end
# the constant's lookup itself: a more specific method (none before it), and the same code mended
c("Y1new", "Y1, YPl", [:Y1], "@eval YPl kk(x::Int) = \"s\"", "Y1, YPl", YB("N1")); c("Y1fine", "Y1, YPl", [:Y1], "YPl.low(x::Int) = 2", "Y1, YPl", YB("N1"))
c("Y1mend", "Y1, YPl", [:Y1], [LOW, "YPl.low(x::Int) = 2"], "Y1, YPl", YB("N1"))
# ne8's: a method of Julia's `length` at a constant global (packages KCst, KB)
c("constcall", "KCst, KB", [:KCst], ["", ""], "KCst", "d(x::Int)::Int = x > 9 ? five(x) : 1")
c("constbad", "KCst, KB", [:KCst], "KB.k(x::Int) = \"a string\"", "KCst", "d(x::Int)::Int = x > 9 ? five(x) : 1")
