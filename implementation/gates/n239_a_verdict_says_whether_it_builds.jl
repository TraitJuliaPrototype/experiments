# Gate (finding 567; move 5, stage 1): with the bounds engine compiled in, an entry that passes says whether it builds ahead. On
# 31 written entries the answer agrees with the closed check of the entry whole; a call at an open type, or over a trait's
# members, is reported as unbacked, not as built; each call is asked once in a world; `program_report` promises a build only
# where every reached entry passes and builds and all the code it reaches is checked.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n239_a_verdict_says_whether_it_builds.jl      (the program: ../b5s1/n239.jl)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "b5s1")
const T = mktempdir()
c = addenv(`$J --startup-file=no --project=$P $D/n239.jl`, "JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$(joinpath(@__DIR__, "..", "ne10"))/prefs-on:@stdlib")
b = IOBuffer(); p = run(pipeline(ignorestatus(c); stdout = b, stderr = b)); s = String(take!(b))
if success(p) && !occursin("WRONG", s) && occursin("n239 program: OK", s)
    println("n239: OK (", count(startswith("right"), split(s, '\n')), " checks)")
else
    println(last(s, 6000)); println("n239: FAILED"); exit(1)
end
