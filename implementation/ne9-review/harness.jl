# ne9-review: small packages: what the check says, what a run does. A file of cases calls `raising`, `fine`, `c`.
#     julia --project=<TraitWorld> harness.jl <cases file> [names…]      (run.sh)
# c(name, :refuse | :pass, body, call[, other owner's module]): the module exports `e` and what the body exports.
using TraitWorld
include(joinpath(@__DIR__, "..", "turn", "stated.jl"))      # (a public function states its result, rule 5: written from the check's own proposals)
const C = Any[]
const A = Ref("")
c(n, want, body, call; dep = A[]) = push!(C, (n, want, body, call, dep))
include(joinpath(pwd(), ARGS[1]))
want = ARGS[2:end]
nw = nf = 0
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
for (n, exp, body, call, dep) in C
    isempty(want) || n in want || continue
    M = "X_" * replace(n, "-" => "_")
    t0 = time()
    verdict, msg = try
        isempty(dep) || include_stated(Main, "module $(M)A\nusing TraitWorld\n@enforce_fully_typed @trait_module\n$dep\nend")
        include_stated(Main, "module $M\nusing TraitWorld\n$(isempty(dep) ? "" : "using ..$(M)A")\n@enforce_fully_typed @trait_module\nexport e\n$body\nend")
        "pass", ""
    catch err
        err = unwrap(err)
        s = sprint(showerror, err)
        (err isa TraitWorld.PackageCheckError ? "refused" : "ERROR"), replace(join(split(s, '\n')[(err isa TraitWorld.PackageCheckError ? 2 : 1):end], " / "), r"\s+" => " ")
    end
    dt = time() - t0
    run = verdict == "pass" ? (try Base.invokelatest(include_string, Main, "$M.$call"); "returns" catch err; string("raises ", nameof(typeof(unwrap(err)))) end) : "-"
    wrong = verdict == "pass" && run == "raises MethodError"
    s = wrong ? "WRONG ACCEPTANCE" : exp === :pass && verdict != "pass" ? "false refusal" : "ok"
    global nw += wrong; global nf += s == "false refusal"
    println(rpad(n, 24), rpad(exp, 8), rpad(verdict, 9), rpad(run, 20), rpad(s, 18), round(dt; digits = 2), " s  ", first(msg, 330)); flush(stdout)
end
println("total: ", nw, " wrong acceptances, ", nf, " false refusals")
