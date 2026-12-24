# Gate (findings 636, 655 to 659; stage chk1 after its review): what a passing check leaves open is said, and a declaration settles a call only
# where its owner's check passed. The first trait of a session is held to its results as any later one; a call in undeclared code that the bound
# does not state is named, counted at the module's end and in its report, carried to a calling package from the image, and a fault at the module's
# own type; the mark of a refused and of an unchecked package is read from its image; an assumed function comes in its box.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n257_nothing_unsaid.jl      (packages and program: ../chk1/pkgs, ../chk1/n257.jl)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "chk1")
const T = mktempdir(); const ENVS = ("JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$D/pkgs:$(joinpath(@__DIR__, "..", "ne10"))/prefs-on:@stdlib")
cmd(a...) = addenv(`$J --startup-file=no --project=$P $a`, ENVS...)
run(pipeline(ignorestatus(cmd("-e", "using TraitWorld, CLack, CBad, CNever")); stdout = devnull, stderr = devnull))
b = IOBuffer(); p = run(pipeline(ignorestatus(cmd("$D/n257.jl")); stdout = b, stderr = b)); s = String(take!(b))
n = count(startswith("right"), split(s, '\n'))
success(p) && !occursin("WRONG", s) && n == 16 || (println(last(s, 8000)); println("n257: FAILED ($n of 16)"); exit(1))
println("n257: OK (16 checks)")
