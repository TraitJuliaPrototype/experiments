# Gate (stage edge, E-996, finding 1009; compiler §3.1, §7.2): a caller that takes a branch of an operation's split without a dispatch (its code inlined, a constant, a direct
# call past the table) answers as new code does once a more specific method is defined, a tie comes, a method is replaced or deleted, a membership is declared or taken back.
# One row for each way the code is taken (`../edge/rows.jl`), with the caller as plain code and in fully typed mode. The same across images: n323.   The random programs: ../edge/rand.sh
# Fails on julia 569d9b62df: the split recorded no lookup for such a branch, only an `invoke` edge at the method's signature, which a more specific method does not end.
# project: TraitWorld
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
include(joinpath(@__DIR__, "..", "edge", "rows.jl"))
fails = 0
for mode in ("", "@enforce_fully_typed "), (k, (what, ds, call, val, a, event, b)) in enumerate(ROWS)
    M = Module(Symbol(:Row, k)); ev(s) = Core.eval(M, Meta.parseall(s)); q(c) = try Core.eval(M, Meta.parse("$c($val)")) catch e; string(nameof(typeof(e))) end
    ev(DECLS); ev(ds); ev(MEMBERS); ev(warm_(val)); occursin("TAKEN", ds) && ev("@implement Sub FX{Int}")
    ev(mode * call); q("c"); x = q("c"); ev(event); y = q("c"); ev(string(mode, "c2", call[2:end])); z = q("c2")
    ok = isequal(x, a) && isequal(y, b) && isequal(z, b); global fails += !ok
    println(ok ? "PASS " : "FAIL ", rpad(what, 32), isempty(mode) ? "plain       " : "fully typed ", x, " then ", y, ok ? "" : "   (want $a then $b; the caller defined now: $z)")
    startswith(event, "Base.flush") && Base.delete_method(which(flush, Tuple{IOBuffer}))        # (Base's function: the next mode asks it anew)
end
fails == 0 || (println("n322_code_without_a_dispatch: FAILED: ", fails, " of ", 2 * length(ROWS)); exit(1))
println("n322_code_without_a_dispatch: OK")
