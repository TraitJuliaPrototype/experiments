# Gate (stage edge, E-996, finding 1009; compiler §3.1, §7.2): a program's closed check (`fully_typed`) answers for the program as it is now. In a session: the check, an edit that changes what an
# operation's branch runs, the check again; beside it the same definitions made at once in a module of their own and checked there. The two reports must be equal, and the edit must change the verdict.
# Fails on julia 569d9b62df (2 of 16 rows): "fully typed" for a program that a build refuses, after a more specific method. Engine off and on: ../edge/checks.sh
# project: TraitWorld
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn); const TW = TraitWorld
include(joinpath(@__DIR__, "..", "edge", "rows.jl"))
const HOLE = "(abs(Base.inferencebarrier(1)); 2)"                            # a body with a call the check refuses
const GOOD = "1"
const PROGS = [
  ("a field",       "main() = (h = H(FX(3)); println(Core.stdout, gsz(h.x)); 0)"),
  ("a vector",      "main() = (v = Grow[FX(3), S1()]; s = 0; for x in v; s += gsz(x); end; println(Core.stdout, s); 0)"),
  ("a parameter",   "@noinline p(x::Grow) = gsz(x); main() = (v = Grow[FX(3), S1()]; for x in v; println(Core.stdout, p(x)); end; 0)"),
  ("a function",    "struct HF; f::Callable{Tuple{Int},Int}; end; @noinline r(h::HF) = h.f(3); k(x::Real) = 1; main() = (println(Core.stdout, r(HF(k))); 0)"),
]
text(r, m) = replace(sprint(show, MIME("text/plain"), r), string(m) => "M", r"Main\.\w+\." => "M.", r":\d+" => "", r"[\w/]*n324\w*\.jl" => "", r"\d+ ms" => "")
mod(n, xs...) = (M = Module(n); for x in xs; Core.eval(M, Meta.parseall(x)); end; M)
check(M) = Base.invokelatest(TW.fully_typed, Base.invokelatest(getglobal, M, :main), ())
bad = 0
for (what, prog) in PROGS, (from, to) in ((GOOD, HOLE), (HOLE, GOOD)), how in ("a more specific method", "the method replaced")
    fn = what == "a function"; first_ = fn ? "k(w::Real) = $from" : "gsz(w::FX) = $from"
    ev2 = how == "the method replaced" ? replace(first_, from => to) : fn ? "k(w::Int) = $to" : "gsz(w::FX{Int}) = $to"
    M = mod(:P, DECLS, first_, MEMBERS, replace(prog, "k(x::Real) = 1; " => "")); a = text(check(M), M); a2 = text(check(M), M); Core.eval(M, Meta.parseall(ev2)); b = text(check(M), M)
    N = mod(:P, DECLS, how == "the method replaced" ? ev2 : first_, MEMBERS, replace(prog, "k(x::Real) = 1; " => ""), ev2); c = text(check(N), N)
    ok = b == c && a != b && a == a2; global bad += !ok
    println(ok ? "PASS " : "FAIL ", rpad(what, 12), " ", from == GOOD ? "good to bad, " : "bad to good, ", how, ": ", first(a, 60) |> repr, " then ", first(b, 60) |> repr); ok || println("   before:\n", a, "\n   after:\n", b, "\n   new:\n", c)
end
bad == 0 || (println("n324_a_check_after_an_edit: FAILED: $bad"); exit(1))
println("n324_a_check_after_an_edit: OK")
