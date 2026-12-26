# chk3 (after ../chk2-review/many.jl): several fully typed modules, loaded in given orders, and U, a fully typed module that uses them at their types (as pairs.jl, whose lines it prints).
#     julia --project=<TraitWorld> load.jl <file> <name> <the order, as W,L,X>       (load.sh)
# m(name, orders, "W" => body, …; plain = names): a body whose first line starts with `using` states what it uses; U last, always.
using TraitWorld
const TW = TraitWorld; const B = TW.Bounds
include(joinpath(@__DIR__, "..", "turn", "stated.jl"))
const PS = Any[]
long(l) = (m = match(r"^((?:@inline )?[\w.!:+*\-<=()]+?\(.*?\)::.*? where \{.*?\}+) = (.*)$", l); m === nothing ? l : "function $(m[1])\nreturn $(m[2])\nend")
longs(s) = join(long.(split(s, '\n')), "\n")
m(n, orders, U, mods...; want = :bad, plain = ()) = push!(PS, (; n, orders, U, mods = Dict(mods...), want, plain))
# p(name, W, L, U): two modules in both orders
p(n, W, L, U; want = :bad) = m(n, ["W,L", "L,W"], U, "W" => W, "L" => L; want)
include(joinpath(@__DIR__, ARGS[1]))
if length(ARGS) == 1; foreach(q -> foreach(o -> println(q.n, " ", o), q.orders), PS); exit(); end
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
short(x, n = 300) = first(replace(string(x), r"\s+" => " ", "TraitWorld.StandIns." => "", "Main." => ""), n)
const q = PS[findfirst(x -> x.n == ARGS[2], PS)]
head(b) = startswith(b, "using") ? split(b, '\n'; limit = 2) : ("", b)
load(n, body, using_ = "") = try
    (u, b) = head(body)
    quiet(() -> include_stated(Main, "module $n\nusing TraitWorld\n$using_\n$u\n$(n in q.plain ? "" : "@enforce_fully_typed @trait_module")\n$(longs(b))\nend")); "loads"
catch e; "REFUSED " * short(sprint(showerror, unwrap(e)), 700) end
rep(n) = try r = quiet(() -> Base.invokelatest(check_bounds, getglobal(Main, n)))
    join([string(v.method.name, ":", v.verdict, isempty(v.faults) ? "" : " " * short(first(v.faults).what, 160)) for v in r.verdicts if v.verdict !== :pass], " | ") |> x -> isempty(x) ? "all pass" : x
catch e; "no report" end
order = split(ARGS[3], ',')
out = String[q.n, string(q.want), ARGS[3]]
push!(out, join(["$n $(load(n, q.mods[n]))" for n in order], " ## "), "")
push!(out, "now: " * join(["$n $(rep(Symbol(n)))" for n in order if !(n in q.plain)], " ## "))
push!(out, "U " * load("U", q.U, "using " * join(["..$n" for n in order], ", ")))
r = try v = quiet(() -> Base.invokelatest(getglobal(Main, :U).go)); string("returns ", short(repr(v), 80), "::", short(typeof(v), 60)) catch e; string("RAISES ", nameof(typeof(unwrap(e))), " ", short(sprint(showerror, unwrap(e)), 160)) end
push!(out, r)
push!(out, try a = Base.invokelatest(B.ask_build, Tuple{typeof(getglobal(Main, :U).go)}, Base.get_world_counter(), TW._build_base()); string("BUILD ", a.state, a.state === :builds ? "" : " " * short(a.why, 200)) catch e; "BUILD raises " * short(sprint(showerror, unwrap(e)), 100) end)
println(join(out, "\t"))
