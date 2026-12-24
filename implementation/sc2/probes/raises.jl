# raises.jl : part 4's rule on small programs, each with what it must say: `refused` names what the call raises, `stays` is a
# program that may be right. A line a program: the case, what the report holds, what was asked.   ../run.sh <log> <this>
using TraitWorld, TraitTables
struct Visit; group::String; hour::Int; conc::Union{Missing,Float64}; end
struct P; x::Int; y::Int; end
mutable struct Q; x::Int; end
const t = Table{Visit}(["group", "hour", "conc"], Column[["a"], [1], Union{Missing,Float64}[1.0]])
only_raises(x) = error("no $x")
todo() = error("todo")
need(x::Int) = x > 0 ? x : error("a positive number")
kind(x) = x isa Int ? 1 : throw(ArgumentError("only integers"))
usage(; code = 1) = (println("usage: …"); exit(code))
finish(code) = code == 0 ? "ok" : exit(code)
serve(; once = false) = (while true; sleep(0.1); once && break; end; 1)
column(t, name) = getproperty(t, name)
deep(t) = column(t, :dose)
cases = [
    (:refused, "a column the schema lacks", () -> length(t.dose)),
    (:refused, "the same by index", () -> length(t[:dose])),
    (:refused, "a selection", () -> nrow(select(t, :group, :dose))),
    (:refused, "rows without missing", () -> nrow(dropmissing(t, :dose))),
    (:refused, "a column, two helpers down", () -> length(deep(t))),
    (:refused, "a field a struct lacks", () -> P(1, 2).z),
    (:refused, "a field set that a struct lacks", () -> (q = Q(1); q.z = 2; q.x)),
    (:refused, "a square root", () -> sqrt(-1.0)),
    (:refused, "a division", () -> div(1, 0)),
    (:refused, "a tuple's place", () -> (1, 2)[3]),
    (:refused, "a conversion", () -> convert(Int, 1.5)),
    (:refused, "an argument out of range", () -> need(-1)),
    (:refused, "an argument of a wrong type", () -> kind("a")),
    (:refused, "on one path only", (x::Int) -> x > 1 ? P(x, 2).z : x),
    (:stays, "error", () -> error("todo")),
    (:stays, "throw", () -> throw(ArgumentError("no"))),
    (:stays, "a helper that only raises", () -> only_raises(1)),
    (:stays, "a function not yet written", () -> todo()),
    (:stays, "an end", () -> exit(1)),
    (:stays, "a usage line", () -> usage()),
    (:stays, "an end by its code", () -> finish(2)),
    (:stays, "a loop for ever", () -> serve()),
    (:stays, "an assertion", () -> (@assert 1 > 2; 1)),
    (:stays, "a raise caught here", () -> try P(1, 2).z catch; 0 end),
    (:stays, "a raise read here", () -> try t.dose; "" catch e; "no" end),
    (:stays, "a column there is", () -> length(t.conc)),
    (:stays, "a number read", () -> parse(Int, "x")),
    (:stays, "a place that may be there", () -> [1, 2][3]),
]
types(f) = hasmethod(f, Tuple{}) ? () : (Int,)
fully_typed_by(f) = fully_typed(f, types(f))
for (want, name, f) in cases
    r = try fully_typed_by(f) catch e; e end
    xs = r isa Exception ? r : r.raising
    got = xs isa Exception ? "ERROR $(sprint(showerror, xs))" : isempty(xs) ? "stays" : "refused"
    raised = want === :stays ? "" : try (types(f) === () ? f() : f(2)); "returns" catch e; first(split(sprint(showerror, e), '\n')) end
    println(got == string(want) ? "ok     " : "DIFFERS", " ", rpad(string(want), 8), rpad(name, 32), xs isa Exception ? got : join(("L$(x.line) $(x.call): $(x.raises)" for x in xs), " | "),
        got == "refused" && !any(x -> x.raises == raised, xs) ? "\n          BUT RAISES $raised" : "")
end
