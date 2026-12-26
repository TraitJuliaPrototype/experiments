# the split of a closed check (compiler §7.6), whose answer rests on every branch: a check, an edit, the check again, beside the same program made at once in a module of its own (as gate n324, whose rows are
# branches that are taken). Here: a branch with no method, a constant's inference between, a call past the bound, a call that a split at the members resolves, a result not used.
# wanted: the two reports equal, and the edit changes the verdict. ENV["ROW"]: one row, its reports printed.      julia --project=<TraitWorld> closed.jl
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn); const TW = TraitWorld
include(joinpath(@__DIR__, "..", "rows.jl"))
const HOLE = "(abs(Base.inferencebarrier(1)); 2)"
const V = "v = Grow[FX(3), S1()]; "
const ROWSC = [  # what; the definitions before the memberships; the program; the edit
  ("a member with no method, then one",      "gsz(w::FX) = 1; o2(w::FX, y) = 1", "main() = ($V s = 0; for x in v; s += o2(x, 2)::Int; end; println(Core.stdout, s); 0)", "o2(w::S1, y) = 1"),
  ("an operation with none, then one",       "gsz(w::FX) = 1; @trait Gr2 begin gz2(x::Gr2)::Int end; gz2(w::S1) = 1; gz2(w::FX{Int}) = 1; @implement Gr2 S1; @implement Gr2 FX{Int}", "main() = (v = Gr2[FX(3), S1()]; s = 0; for x in v; s += gz2(x); end; println(Core.stdout, s); 0)", "Base.delete_method(which(gz2, Tuple{FX{Int}}))"),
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
text(r, m) = replace(sprint(show, MIME("text/plain"), r), string(m) => "M", r"Main\.\w+\." => "M.", r":\d+" => "", r"[\w/]*closed\w*\.jl" => "", r"\d+ ms" => "")
mod(n, xs...) = (M = Module(n); for x in xs; Core.eval(M, Meta.parseall(x)); end; M)
check(M) = try Base.invokelatest(TW.fully_typed, Base.invokelatest(getglobal, M, :main), ()) catch e; "raises $(typeof(e))" end
for (what, defs, prog, ev) in ROWSC
    haskey(ENV, "ROW") && ENV["ROW"] != what && continue
    r = try
        M = mod(:P, DECLS, defs, MEMBERS, prog); a = text(check(M), M); a2 = text(check(M), M); Core.eval(M, Meta.parseall(ev)); b = text(check(M), M)
        N = mod(:P, DECLS, defs, MEMBERS, prog, ev); c = text(check(N), N)
        haskey(ENV, "ROW") && println("before:\n", a, "\nafter:\n", b, "\nnew:\n", c)
        string(b == c ? "PASS " : "STALE", a != b || a == c ? "" : " ", a == c ? " (the edit changes nothing)" : "", a == a2 ? "" : " (not the same twice)", " ", rpad(what, 44), first(split(a, '\n')[1], 30), " then ", first(split(b, '\n')[1], 30), ", new ", first(split(c, '\n')[1], 30))
    catch e; string("ERROR ", what, ": ", first(sprint(showerror, e), 200)) end
    println(r)
end
