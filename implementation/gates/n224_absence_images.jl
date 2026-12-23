# Gate (compiler §5.6; findings 510, 501): n223's callers in package images, compiled where no membership holds; the family and
# the element's membership in other images, or in the session, in every order. Programs: `../m510/images.jl`, `../m510/pkgs`; the
# images go to a depot of the gate's own.
#     julia --project=<TraitWorld> n224_absence_images.jl          fails on cbae4ae030 (signal 4)
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "m510")
const T = mktempdir(); const ENVS = ("JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$D/pkgs:@stdlib")
cmd(a...) = addenv(`$J --startup-file=no --project=$P $a`, ENVS...)
run(pipeline(cmd("-e", "using TraitWorld, FTypes, FUse, FFam, FElt, FBoth, FUseFam, FLow, FJoin, FLowJoin"); stdout = devnull, stderr = devnull))
fails = String[]
for k in ("FUse fam elt", "FUse FFam FElt", "FUse FElt FFam", "FUse FBoth", "FElt FUse FFam", "FBoth FUse", "FUseFam FElt", "FUse FLowJoin", "FUse FLow FElt FJoin")
    b = IOBuffer(); p = run(pipeline(ignorestatus(cmd("$D/images.jl", split(k)...)); stdout = b, stderr = devnull)); s = String(take!(b))
    good = success(p) && !occursin("WRONG", s) && occursin("right", s); println(good ? "PASS " : "FAIL ", k); good || (println("    ", replace(rstrip(s), "\n" => "\n    ")); push!(fails, k))
end
isempty(fails) || (println("n224_absence_images: FAILED: ", join(fails, ", ")); exit(1))
println("n224_absence_images: OK")
