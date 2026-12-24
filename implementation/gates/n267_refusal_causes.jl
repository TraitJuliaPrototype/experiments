# Gate (finding 742, stage err): what a refusal says (traits §14, §16).
# 1. One entry per cause, and every refused call under exactly one: the entries' calls together are the full list, `report.sites`.
# 2. The entry names the value whose type is not known, at the program's own line; a name that is not defined is called that.
# 3. Where the session ran the code, the repair is the type it saw.
# 4. The full list is as before the rewriting: a refusal adds and loses no call. The report calls none of the library's own methods a pirate's.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n267_refusal_causes.jl
using TraitWorld
bad = String[]; must(what, ok) = ok || push!(bad, what)
module P
const BOX = Ref{Any}(Dict{String,Any}("xs" => [1.0, 2.0], "n" => 3))
struct Table; cols::Vector{Any}; end
column(t::Table, i::Int) = t.cols[i]
mean1(xs) = sum(xs) / length(xs)
counter = 0
function one(n::Int)                     # one value, four calls on it and on what comes of it
    v = BOX[]["xs"]
    m = mean1(v)
    s = m + 1.0
    println(s)
    println(length(v))
    return n
end
function two(n::Int)                     # two values
    a = column(Table(Any[[1, 2]]), 1)
    b = BOX[]
    println(sum(a))
    println(length(b))
    return n
end
undefined_name(n::Int) = (println(colums(n)); n)
columns(n::Int) = n
a_global(n::Int) = (println(counter + n); n)
function assigned_twice(n::Int)
    x = n > 3 ? 1.5 : "text"
    for i in 1:n; x = i > 2 ? Any[1][1] : x; end
    println(x)
    return n
end
through(x) = println(x)
through_a_callee(n::Int) = (through(BOX[]); n)
settled(n::Int) = (println(n + 1); n)
end
report(f) = fully_typed(f, (Int,))
text(r) = sprint(show, MIME"text/plain"(), r)
line(f, text) = (m = only(methods(f)); findfirst(contains(text), readlines(String(m.file))))
P.one(1)
for (name, n) in ((:one, 1), (:two, 2), (:undefined_name, 1), (:a_global, 1), (:assigned_twice, 1), (:through_a_callee, 1))
    r = report(getglobal(P, name))
    must("$name is refused", !isempty(r.sites))
    must("$name: $(length(r.causes)) causes, not $n", length(r.causes) == n)
    must("$name: a call is under no cause, or under two", sort!(reduce(vcat, (c.calls for c in r.causes); init = Int[])) == collect(eachindex(r.sites)))
    must("$name: an entry is not in the program", all(c -> endswith(String(c.file), "n267_refusal_causes.jl"), r.causes))
    must("$name: a pirate", !contains(text(r), "pirate"))
    must("$name: longer than 25 lines:\n$(text(r))", count('\n', text(r)) < 25)
end
r = report(P.one); c = r.causes[1]
must("one: names the value: $(c.what)", contains(c.what, "BOX[]")); must("one: more than one call under it", length(c.calls) > 1)
must("one: the seen type: $(c.repair)", any(contains("Vector{Float64}"), c.repair) || any(contains("Dict{String"), c.repair))
r = report(P.undefined_name); c = r.causes[1]
must("undefined: $(c.kind) $(c.what)", c.kind === :undefined && c.what == "colums"); must("undefined: the near name: $(c.repair)", any(contains("columns"), c.repair))
r = report(P.a_global); c = r.causes[1]
must("a global: $(c.kind) $(c.what)", c.kind === :global && c.what == "counter"); must("a global: const: $(c.repair)", any(contains("const counter"), c.repair))
r = report(P.through_a_callee); c = r.causes[1]
must("through a callee: at the caller's value: $(c.what)", contains(c.what, "BOX[]"))
must("settled has no cause", (r = report(P.settled); isempty(r.causes) && isempty(r.sites)))
isempty(bad) || (foreach(println, bad); println("n267: FAILED"); exit(1))
println("n267: OK")
