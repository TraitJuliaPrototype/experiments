# Gate (the user, 2026-12-23, "the ability to encode assumptions"; findings 641, 642; stage chk1): `@assume f(x)::T` in fully typed packages with
# images. Their verdicts pass and are kept; the assumptions are listed across packages, and counted where a module's check is reported;
# a wrong one raises where it stands and names itself; a later package that adds a method for its own type to each assumed function ends no
# code and no verdict of theirs; `check_assumptions` finds a member with no method and a result of another type, and says what it cannot tell.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n253_assumptions.jl      (packages and program: ../chk1/pkgs, ../chk1/n253.jl)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "chk1")
const T = mktempdir(); const ENVS = ("JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$D/pkgs:$(joinpath(@__DIR__, "..", "ne10"))/prefs-on:@stdlib")
cmd(a...) = addenv(`$J --startup-file=no --project=$P $a`, ENVS...)
run(pipeline(ignorestatus(cmd("-e", "using TraitWorld, ACaller, ALater")); stdout = devnull, stderr = devnull))
b = IOBuffer(); p = run(pipeline(ignorestatus(cmd("$D/n253.jl")); stdout = b, stderr = b)); s = String(take!(b))
n = count(startswith("right"), split(s, '\n'))
success(p) && !occursin("WRONG", s) && n == 14 || (println(last(s, 6000)); println("n253: FAILED ($n of 14)"); exit(1))
println("n253: OK (14 checks)")
