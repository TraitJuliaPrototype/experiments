# a package's check of an entry (`fully_typed(f, types; package = true)`), kept between calls: a call that a program's build branches over the members it has (the function barrier, compiler §2.7) is typed as
# inference finds it at the call's types, so the check rests on that lookup. The check, an edit of the function behind the barrier, the check again, beside the same code made at once.
# wanted: the two reports equal.      julia --project=<TraitWorld> package.jl
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn); const TW = TraitWorld
include(joinpath(@__DIR__, "..", "rows.jl"))
const HOLE = "(abs(Base.inferencebarrier(1)); 2)"
const Q = "gsz(w::FX) = 1; q(x::Int) = x; q(x::String) = $HOLE; "
const ROWSP = [
  ("a barrier, its result's type",         Q * "bar(x::T) where {T} = 1", "h(x::Grow) = q(bar(x))", "bar(x::T) where {T} = \"a\""),
  ("a barrier, a more specific method",    Q * "bar(x::T) where {T} = 1", "h(x::Grow) = q(bar(x))", "bar(x::T) where {T<:Grow} = \"a\""),
  ("a barrier, its result a constant",     Q * "bar(x::T) where {T} = 1; q2(x) = x == 1 ? 1 : $HOLE", "h(x::Grow) = q2(bar(x))", "bar(x::T) where {T} = 7"),
  ("the member's type chooses the method", Q * "o(w::Grow) = 1; o(w::S1) = 2", "h(x::Grow) = q(o(x))", "o(w::Grow) = \"a\""),
  ("an operation",                         Q, "h(x::Grow) = q(gsz(x))", "gsz(w::FX{Int}) = 2"),
]
text(r, m) = replace(sprint(show, MIME("text/plain"), r), string(m) => "M", r"Main\.\w+\." => "M.", r":\d+" => "", r"[\w/]*package\w*\.jl" => "", r"\d+ ms" => "")
mod(n, xs...) = (M = Module(n); for x in xs; Core.eval(M, Meta.parseall(x)); end; M)
get_(M, n) = Base.invokelatest(getglobal, M, n)
check(M) = Base.invokelatest(TW.fully_typed, get_(M, :h), (get_(M, :Grow),); package = true)
for (what, defs, prog, ev) in ROWSP
    r = try
        M = mod(:P, DECLS, defs, MEMBERS, prog); a = text(check(M), M); check(M); Core.eval(M, Meta.parseall(ev)); b = text(check(M), M)
        N = mod(:P, DECLS, defs, MEMBERS, prog, ev); c = text(check(N), N)
        string(b == c ? "PASS " : "STALE", a == c ? " (the edit changes nothing)" : "", " ", rpad(what, 40), first(split(a, '\n')[1], 30), " then ", first(split(b, '\n')[1], 30), ", new ", first(split(c, '\n')[1], 30))
    catch e; string("ERROR ", what, ": ", first(sprint(showerror, e), 300)) end
    println(r)
end
