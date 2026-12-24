# Gate (findings 662, 674, 700, 701, 710; stage chk2): every part of an argument's type is settled by the contract or by a method that covers it; code given to
# another package's function at a `Callable{A, S}` that every method states is checked there; a function known by an intersection with a `Callable` is
# called; another package's member type gives the contract's result met with Julia's. Chosen programs of ../chk2's twins, by ../chk1-review/harness.jl: a wrong one is refused, a right one passes and its calls run.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n260_every_part_settled.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = abspath(joinpath(@__DIR__, ".."))
bad = String[]; n = 0
for (f, rx, least) in (("parts", raw"^(openT|elem|box)/(own-op|dep-fn)/(string|any)/|^conc/dep-op/nothing/|^callee/|^self/|^first-T/", 60), ("given", raw"^[GDCUM]:", 45), ("calls", raw"^n:(fn/0|fn/8|two/3)$|^[wr]:|^m:(any|state|two-states)/(open|trait|union)", 15))
    b = IOBuffer(); c = addenv(`$J --startup-file=no --project=$P $D/chk1-review/harness.jl $D/chk2/$f.jl 0/1 $rx`, "JULIA_LOAD_PATH" => "@:$D/ne10/prefs-on:@stdlib")
    p = run(pipeline(ignorestatus(c); stdout = b, stderr = b)); s = String(take!(b))
    rows = filter(x -> length(x) >= 5, [split(l, '\t') for l in split(s, '\n')])
    success(p) && length(rows) >= least || push!(bad, "$f: $(length(rows)) rows, $least at least: $(last(s, 1500))")
    # (a type under one of Julia's abstract containers that breaks its contract is refused at its module's end: finding 887)
    foreach(r -> r[4] == "ok" || r[2] != "pass" && r[4] == "ERROR" && contains(r[6], "ImplementError") && contains(r[6], "`, and code at any `") || push!(bad, join(r[1:min(end, 6)], " | ")), rows); global n += length(rows)
end
isempty(bad) || (foreach(println, bad); println("n260: FAILED ($(length(bad)) of $n)"); exit(1))
println("n260: OK ($n programs)")
