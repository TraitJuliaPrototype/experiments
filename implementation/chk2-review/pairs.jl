# chk2-review: pairs of fully typed modules, W (a checked package) and L (the owner of the type My), and U, a fully typed module that uses both at My.
#     julia --project=<TraitWorld> pairs.jl <file of pairs> <name> <W|L: which of the two is loaded first>       (pairs.sh: each in a session of its own)
# p(name, W, L, U; want): `want` :ok (right in either order) | :bad (L's method is wrong). A line: who loads, W's verdicts after, U's, what the run gives, its build.
using TraitWorld
const TW = TraitWorld; const B = TW.Bounds
const PS = Any[]
long(l) = (m = match(r"^((?:@inline )?[\w.!:+*\-<=()]+?\(.*?\)::.*? where \{.*?\}+) = (.*)$", l); m === nothing ? l : "function $(m[1])\nreturn $(m[2])\nend")
longs(s) = join(long.(split(s, '\n')), "\n")
p(n, W, L, U; want = :bad, trait = "FloatLike") = push!(PS, (; n, W, L, U, want))
include(joinpath(@__DIR__, ARGS[1]))
if length(ARGS) == 1; foreach(q -> println(q.n), PS); exit(); end
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
short(x, n = 300) = first(replace(string(x), r"\s+" => " ", "TraitWorld.StandIns." => "", "Main." => ""), n)
const q = PS[findfirst(x -> x.n == ARGS[2], PS)]
load(n, body, using_ = "") = try
    quiet(() -> include_string(Main, "module $n\nusing TraitWorld\n$using_\n@enforce_fully_typed @trait_module\n$(longs(body))\nend")); "loads"
catch e; "REFUSED " * short(sprint(showerror, unwrap(e)), 700) end
rep(n) = try r = quiet(() -> Base.invokelatest(check_bounds, getglobal(Main, n)))
    join([string(v.method.name, ":", v.verdict, isempty(v.faults) ? "" : " " * short(first(v.faults).what, 160)) for v in r.verdicts if v.verdict !== :pass], " | ") |> x -> isempty(x) ? "all pass" : x
catch e; "no report" end
order = ARGS[3] == "W" ? (:W, :L) : (:L, :W)
out = String[q.n, string(q.want), "first $(order[1])"]
for n in order; push!(out, "$n $(load(n, getfield(q, n)))"); end
push!(out, "W now: " * rep(:W))
push!(out, "U " * load(:U, q.U, "using ..W, ..L"))
r = try v = quiet(() -> Base.invokelatest(getglobal(Main, :U).go)); string("returns ", short(repr(v), 80), "::", short(typeof(v), 60)) catch e; string("RAISES ", nameof(typeof(unwrap(e))), " ", short(sprint(showerror, unwrap(e)), 160)) end
push!(out, r)
push!(out, try a = Base.invokelatest(B.ask_build, Tuple{typeof(getglobal(Main, :U).go)}, Base.get_world_counter(), TW._build_base()); string("BUILD ", a.state, a.state === :builds ? "" : " " * short(a.why, 200)) catch e; "BUILD raises " * short(sprint(showerror, unwrap(e)), 100) end)
println(join(out, "\t"))
