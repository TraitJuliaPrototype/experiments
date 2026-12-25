# Gate (stage drops, E-990, findings 941, 965, 966; compiler §4.8): a lookup at a type that names a set drops the methods that do not meet the call, and one that
# meets it only where others cover it. A membership brings the method back, and the caller compiled before answers as new code does. One row for each way the
# drop is decided or narrowed (`../drops/rows.jl`): a type, a union, a bound, a nested bound, a supertype, a tuple of any length, any number of arguments, an
# intersection on either side, a kind, a type value, a variable shared by two arguments, a set through a set. And a membership of a type that no method of the
# row takes ends no caller (each row, three memberships). On f62ad2edb9 two rows answer the fallback, and five callers end at a membership of another type.
#   The random lookups: ../drops/rand.sh
# project: TraitWorld
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
include(joinpath(@__DIR__, "..", "drops", "rows.jl"))
fails = 0; check(what, ok, more = "") = (ok || (global fails += 1); println(ok ? "PASS " : "FAIL ", what, ok ? "" : more))
for (k, r) in enumerate(ROWS)
    M = Module(Symbol(:Row, k)); ev(s) = Core.eval(M, Meta.parseall(s)); ev("using TraitWorld"); ev(DECLS); what, _, _, now, later, args, want = r
    foreach(e -> ev("@implement $e"), now); ev(decl(r, k)); ev(caller(r, k))
    ask() = Base.invokelatest() do; f, H = getglobal(M, Symbol(:c, k)), getglobal(M, Symbol(:H, k)); h = try Base.invokelatest(H, ev("($args,)")...) catch e; e isa MethodError || e isa TypeError || rethrow(); return nothing end; Base.invokelatest(f, h); end
    c, H = Base.invokelatest(getglobal, M, Symbol(:c, k)), Base.invokelatest(getglobal, M, Symbol(:H, k)); @assert Base.invokelatest(precompile, c, (H,))
    for e in unrelated(r); ev("@implement $e"); end
    check("$what: its code holds after memberships of other types", Base.invokelatest(live, c)); Base.invokelatest(precompile, c, (H,))
    got = Any[]; for e in later; ev("@implement $e"); push!(got, ask()); Base.invokelatest(precompile, c, (H,)); end
    check("$what: after $(join(later, ", ")): $(join(want, ", "))", got == want, " (got $(join(got, ", ")))")
end
fails == 0 || (println("n312_drops_brought_back: FAILED: ", fails); exit(1))
println("n312_drops_brought_back: OK")
