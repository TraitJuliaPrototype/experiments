# Gate n239's program (../gates/n239_a_verdict_says_whether_it_builds.jl), in a process with the engine compiled in.
using TraitWorld
const TW = TraitWorld; const B = TW.Bounds
const BAD = String[]
check(ok, what) = (println(ok ? "right " : "WRONG ", what); ok || push!(BAD, what))
state(r, n) = (es = filter(e -> e.verdict.method.name === n, r.entries); isempty(es) ? :none : es[1].state)

# (1) each written entry's state against the closed check of the entry whole
include("gaps.jl")
# (in one statement: a new global moves the world on, and the verdicts and the answers are kept per world)
r, again = let x = builds_ahead(Gaps); (x, builds_ahead(Gaps)); end
world = Base.get_world_counter()
for e in r.entries
    e.verdict.verdict === :pass || continue
    whole = B.ask_build(e.verdict.sig, world, TW._build_base()).state
    check(e.state === :builds ? whole !== :fails : e.state === :fails ? whole === :fails : true, "$(e.verdict.method.name): $(e.state), whole $whole")
end
check(count(e -> e.state === :fails, r.entries) == 7, "7 entries pass and do not build")     # (what prints an unknown value builds)
check(count(e -> e.state === :builds, r.entries) == 19, "19 entries pass and build")      # (`logs`, `@info`, passes: unbacked, it splits over `IO`)
# (2) asked once in a world
check(r.asked > 40 && again.asked == 0, "asked once: $(r.asked), then $(again.asked)")

# (3) what only a program answers: a call at a type the entry leaves open, and one that splits over a trait's members
module Lib
using TraitWorld
@warn_not_fully_typed @trait_module
export Shape, area, twice, firstlen, shows, lines
@trait Shape begin; area(s::Shape)::Float64; end
twice(s::Shape)::Float64 = 2 * area(s)
firstlen(v::Vector{T}) where {T} = length(v)
shows(v::Vector{Any})::String = string(length(sort(v)))
lines(x::Int)::String = string(x, "!")
end
module Plain; f(x) = x + 1; end
L = builds_ahead(Lib)
check(state(L, :firstlen) === :unbacked, "a call at an open type is unbacked")
check(state(L, :twice) === :builds, "an operation at an open value: the member answers")
check(L.entries[findfirst(e -> e.verdict.method.name === :twice, L.entries)].by_members == 1, "and it is counted")
check(state(L, :shows) === :fails && state(L, :lines) === :builds, "sort of a Vector{Any} does not build, string of an Int does")

# (4) programs: one whose reached entries all pass and build; one that reaches an entry that does not; one with unchecked code
module Prog
using TraitWorld, ..Lib, ..Plain
struct Sq; a::Float64; end
@implement Shape Sq begin; area(s) = s.a * s.a; end
good(n::Int)::String = lines(n)
bad(n::Int)::String = shows(Any[n, "b"])
plain(n::Int)::String = lines(Plain.f(n))
end
R(f) = Base.invokelatest(program_report, f, (Int,))
g, b, p = R(Prog.good), R(Prog.bad), R(Prog.plain)
check(isempty(g.check.refusals) && promised(g) && length(g.entries) == 1, "a program of entries that build is promised")
check(!isempty(b.check.refusals) && !promised(b) && any(e -> e.state === :fails, b.entries), "a program that reaches an entry that does not build is not, and its own check refuses it")
check(isempty(p.check.refusals) && !promised(p) && any(x -> x.first === Plain, p.unchecked), "a program that reaches unchecked code builds and is not promised")
s = sprint(show, MIME"text/plain"(), b); check(occursin("passes, does not build ahead", s) && occursin("sort", s), "the report names the call")
s = sprint(show, MIME"text/plain"(), p); check(occursin("do not promise", s), "the report does not present 0 errors as the check's")
println(isempty(BAD) ? "n239 program: OK" : "n239 program: FAILED"); exit(isempty(BAD) ? 0 : 1)
