# Gate (finding 424; compiler §4.8): the application of a type whose bound asks an open set, `Foo{HT}` with
# `Foo{T<:Base.Equatable}`, folds with the edge of what the bound asked. In a process of its own (`../m424/user.jl`), with
# the library as users get it: a function that applies the type while `HT` is no member raises `TypeError`; once `HT`
# implements the trait it makes the value (on `next` 91711cfeda the process dies, "Unreachable reached"), and inside a
# `try` it takes the new branch (there it keeps the old one); once the membership has ended both raise again.
# project: TraitWorld
#     julia --project=<TraitWorld> n180_applied_bound_crash.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const WANT = ["none: make TypeError, tried raises", "member: make HT(1), tried made", "ended: make TypeError, tried raises"]
out = IOBuffer()
p = run(pipeline(ignorestatus(`$J --startup-file=no --project=$(dirname(Base.active_project())) $(joinpath(@__DIR__, "..", "m424", "user.jl"))`); stdout = out, stderr = out))
s = String(take!(out)); bad = filter(w -> !occursin(w, s), WANT)
ok = success(p) && isempty(bad)
ok || (println("missing: ", join(bad, "; ")); foreach(l -> println("  ", first(l, 200)), first(split(s, '\n'), 12)))
println("n180_applied_bound_crash: ", ok ? "OK" : "FAILED (exit $(p.exitcode), signal $(p.termsignal))"); ok || exit(1)
