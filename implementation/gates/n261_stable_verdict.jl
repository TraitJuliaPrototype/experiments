# Gate (findings 663, 664, 680 and the session's warning; stage chk2): a verdict is a property of the package. After a later fully typed module's six numbers and
# two collections no kept verdict of ../chk2/pkgs/VStable ended, and a second check says what the first did; it says the same after its kept answers were
# asked first (another order of Julia's inference). An entry that passed runs and says nothing, at any types; a method defined after its module's check is settled by its
# own; a helper that no check read, and a method's own mode, raise. A number's owner may call `zero` at it.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n261_stable_verdict.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "chk2")
const T = mktempdir(); const ENVS = ("JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$D/pkgs:$(joinpath(@__DIR__, "..", "ne10"))/prefs-on:@stdlib")
function out(a...)
    b = IOBuffer(); p = run(pipeline(ignorestatus(addenv(`$J --startup-file=no --project=$P $a`, ENVS...)); stdout = b, stderr = b)); s = String(take!(b))
    return success(p), s
end
bad = String[]; must(what, ok, s) = ok || push!(bad, string(what, ": ", last(s, 2500)))
out("-e", "using TraitWorld, VStable")
# (`middle` rests on what no kept question names, so it is held in no session and checked again in each: the 1; its verdict is compared below as the others')
ok, s = out("$D/later.jl", "VStable")
must("a later module's members", ok && occursin("before\tpass 5 of 5", s) && occursin("after\tpass 5 of 5", s) && occursin(r"kept verdicts of 5: ended by the load of its dependencies [01], by the later module 0", s) && !occursin("CHANGED", s), s)
ok, s = out("$D/warns.jl"); must("the session's warning", ok && !occursin("WRONG", s) && count(startswith("right"), split(s, '\n')) == 10, s)
ok, s = out("$D/bad680.jl", "ok1"); must("a number's own zero", ok && occursin("ok1  own zero(T), read: accepted", s), s)
ok, s = out("$D/bad680.jl", "bad1"); must("a number's own zero that leaves its value to dispatch", ok && occursin("REFUSED", s), s)
isempty(bad) || (foreach(println, bad); println("n261: FAILED"); exit(1))
println("n261: OK")
