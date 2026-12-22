# w352-review (E-719): what every later compile pays once one member's check has failed (the flag member_ended_any stays set).
#   sticky.jl <plain|lib|fail> <blocks|tests>   plain: no trait package; lib: loaded, no failure; fail: one failure first
#   blocks   600 new functions and 300 new top-level blocks    tests   Base's test files, compile-heavy plain code
using Test, Random
const how, what = ARGS[1], ARGS[2]
if how != "plain"; Core.eval(Main, :(using RP)); end
if how == "fail"; println("sticky: ", Core.eval(Main, :(RP.run1(RP.nspf, 3)))); end
function blocks()
    for k in 1:600; Core.eval(Main, :($(Symbol(:p, k))(x) = (v = [x + i for i in 1:3]; sum(v) + length(string(x, $k))))); Base.invokelatest(getglobal(Main, Symbol(:p, k)), k); end
    for k in 1:300; Core.eval(Main, :(let s = 0; for i in 1:3; s += i * $k; end; s; end)); end
end
t0 = time_ns()
if what == "blocks"; blocks(); else

    for f in ("iterators", "sets", "dict", "intfuncs"); m = Module(); Core.eval(m, :(using Test, Random)); Core.eval(m, :(include(x) = Base.include($m, x)))
        r = try; @testset "$f" begin Base.include(m, joinpath(Sys.BINDIR, "..", "..", "test", f * ".jl")); end; "passed"; catch e; "failed " * first(sprint(showerror, e), 80); end
        println("sticky: ", f, " ", r isa String ? r : "passed"); end
end
n = try [Int(ccall(:jl_w352r_count, Csize_t, (Cint,), i)) for i in 0:4] catch; nothing end
println("sticky: ", how, " ", what, " ", round((time_ns() - t0) / 1e6; digits = 0), " ms", n === nothing ? "" : "; outermost inferences $(n[1]), with the flag set $(n[2]), functions ended by the rule $(n[3]), blocks ended $(n[4]), notes failed $(n[5])")
