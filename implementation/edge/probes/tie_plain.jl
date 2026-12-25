# plain Julia's equivalent of tie_deleted.jl: two methods tie, one is deleted from code that runs in the newest or in an older world; wanted 1
t(f) = try Base.invokelatest(f) catch e; nameof(typeof(e)) end
function row(newest)
    M = Module(); ev(s) = Core.eval(M, Meta.parseall(s)); get_(n) = Base.invokelatest(getglobal, M, n)
    ev("op(x::Integer, y) = 7; op(x, y::Integer) = 28; f() = op(1, 1)"); a = t(get_(:f))
    m = Base.invokelatest(which, get_(:op), (Any, Int)); newest ? Base.invokelatest(Base.delete_method, m) : Base.delete_method(m)
    b = t(get_(:f)); ev("n() = op(1, 1)"); println(newest ? "newest world: " : "older world:  ", a, " then ", b, ", new code ", t(get_(:n)), b == 7 ? "" : "   STALE")
end
row(true); row(false)
