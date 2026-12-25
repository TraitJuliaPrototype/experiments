# Gate (stage edge, E-996, finding 1009; compiler §3.1, §7.6): a kept check's answer rests on every lookup it was found by. The check, an edit, the check again, beside the same code made at once and checked
# there: the two reports must be equal, and the edit must change the verdict. (1) A program's check, whose split is over every member: branches taken, a member that no method takes, the join of the results.
# (2) A package's check (`package = true`) at a call that its programs branch over: the result inference found there.
# Fails on julia 569d9b62df (10 of 15 rows).
# project: TraitWorld
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn); const TW = TraitWorld
include(joinpath(@__DIR__, "..", "edge", "rows.jl"))
const HOLE = "(abs(Base.inferencebarrier(1)); 2)"                            # a body with a call the check refuses
const V = "v = Grow[FX(3), S1()]; "
const Q = "gsz(w::FX) = 1; q(x::Int) = x; q(x::String) = $HOLE; "
const ROWSC = [  # what; the definitions before the memberships; the program; the edit
  ("a constant between, good to bad",        "gsz(w::FX) = 1; gs2(w::FX, y) = y > 1 ? 1 : 2; gs2(w::S1, y) = 1", "@noinline p(x::Grow, y) = gs2(x, y); main() = ($V for x in v; println(Core.stdout, p(x, 2)); end; 0)", "gs2(w::FX{Int}, y) = $HOLE"),
  ("a constant between, bad to good",        "gsz(w::FX) = 1; gs2(w::FX, y) = y > 1 ? $HOLE : 2; gs2(w::S1, y) = 1", "@noinline p(x::Grow, y) = gs2(x, y); main() = ($V for x in v; println(Core.stdout, p(x, 2)); end; 0)", "gs2(w::FX{Int}, y) = 1"),
  ("no operation, good to bad",              "gsz(w::FX) = 1; o(w::FX) = 1; o(w::S1) = 2", "main() = ($V for x in v; println(Core.stdout, o(x)); end; 0)", "o(w::FX{Int}) = $HOLE"),
  ("no operation, bad to good",              "gsz(w::FX) = 1; o(w::FX) = $HOLE; o(w::S1) = 2", "main() = ($V for x in v; println(Core.stdout, o(x)); end; 0)", "o(w::FX{Int}) = 1"),
  ("its result's type, good to bad",         "gsz(w::FX) = 1; o(w::FX) = 1; o(w::S1) = 2; q(x::Int) = x; q(x::String) = $HOLE", "main() = ($V for x in v; println(Core.stdout, q(o(x))); end; 0)", "o(w::FX{Int}) = \"a\""),
  ("its result's type, bad to good",         "gsz(w::FX) = 1; o(w::FX) = \"a\"; o(w::S1) = 2; q(x::Int) = x; q(x::String) = $HOLE", "main() = ($V for x in v; println(Core.stdout, q(o(x))); end; 0)", "o(w::FX{Int}) = 1"),
  ("a result not used, good to bad",         "gsz(w::FX) = 1", "main() = ($V for x in v; gsz(x); end; println(Core.stdout, 1); 0)", "gsz(w::FX{Int}) = $HOLE"),
  ("a constant result, then another",        "gsz(w::FX) = 1; o(w::FX) = 1; o(w::S1) = 1; q(x) = x == 1 ? 1 : $HOLE", "main() = ($V for x in v; println(Core.stdout, q(o(x))); end; 0)", "o(w::FX{Int}) = 7"),
  ("a constant result through a function",   "gsz(w::FX) = 1; o(w::FX) = 1; o(w::S1) = 1; q(x) = x == 1 ? 1 : $HOLE", "@noinline p(x::Grow) = o(x); main() = ($V for x in v; println(Core.stdout, q(p(x))); end; 0)", "o(w::FX{Int}) = 7"),
  ("the forwarder's wrapper",                "gsz(w::FX) = 1; gsw(x::Compiled{<:Grow}) = 1", "main() = ($V for x in v; println(Core.stdout, gsz(compiled_for(x))); end; 0)", "gsz(w::FX{Int}) = $HOLE"),
  ("a function, no signature",               "gsz(w::FX) = 1; k(x::Real) = 1", "struct HF; f::Callable; end; @noinline r(h::HF) = h.f(3); main() = (println(Core.stdout, r(HF(k))); 0)", "k(x::Int) = $HOLE"),
  ("a member that no method takes, a function", "gsz(w::FX) = 1; k(x::String) = 1; k2(x::Int) = 2", "struct HF; f::Callable; end; @noinline r(h::HF) = h.f(3); main() = (println(Core.stdout, r(HF(k))); println(Core.stdout, r(HF(k2))); 0)", "k(x::Int) = $HOLE"),
]
const ROWSP = [
  ("a barrier, its result's type",         Q * "bar(x::T) where {T} = 1", "h(x::Grow) = q(bar(x))", "bar(x::T) where {T} = \"a\""),
  ("a barrier, a more specific method",    Q * "bar(x::T) where {T} = 1", "h(x::Grow) = q(bar(x))", "bar(x::T) where {T<:Grow} = \"a\""),
  ("the member's type chooses the method", Q * "o(w::Grow) = 1; o(w::S1) = 2", "h(x::Grow) = q(o(x))", "o(w::Grow) = \"a\""),
]
text(r, m) = replace(sprint(show, MIME("text/plain"), r), string(m) => "M", r"Main\.\w+\." => "M.", r":\d+" => "", r"[\w/]*n325\w*\.jl" => "", r"\d+ ms" => "")
mod(xs...) = (M = Module(:P); for x in xs; Core.eval(M, Meta.parseall(x)); end; M)
get_(M, n) = Base.invokelatest(getglobal, M, n)
program(M) = text(Base.invokelatest(TW.fully_typed, get_(M, :main), ()), M)
package(M) = text(Base.invokelatest(TW.fully_typed, get_(M, :h), (get_(M, :Grow),); package = true), M)
bad = 0
for (check, rows) in ((program, ROWSC), (package, ROWSP)), (what, defs, code, ev) in rows
    M = mod(DECLS, defs, MEMBERS, code); a = check(M); a2 = check(M); Core.eval(M, Meta.parseall(ev)); b = check(M)
    c = check(mod(DECLS, defs, MEMBERS, code, ev))
    ok = b == c && a != b && a == a2; global bad += !ok
    println(ok ? "PASS " : "FAIL ", rpad(check === program ? "a program" : "a package", 10), rpad(what, 46), repr(first(a, 28)), " then ", repr(first(b, 28))); ok || println("   before:\n", a, "\n   after:\n", b, "\n   new:\n", c)
end
bad == 0 || (println("n325_a_check_rests_on_its_lookups: FAILED: $bad"); exit(1))
println("n325_a_check_rests_on_its_lookups: OK")
