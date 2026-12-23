# Gate (finding 440; compiler §4.8): the types and the code of n210 in package images: the membership in the session, in a
# package loaded after or before them, in one the image was written with, and both kinds of image in one session. On `next`
# e3ca681860 the last ends with signal 11: two images hold one type with two layouts. Programs: `../m440/images.jl`,
# `../m440/pkgs`; the images go to a depot of the gate's own.
#     julia --project=<TraitWorld> n211_field_bound_images.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "m440")
const T = mktempdir(); const ENVS = ("JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$D/pkgs:@stdlib")
cmd(a...) = addenv(`$J --startup-file=no --project=$P $a`, ENVS...)
run(pipeline(cmd("-e", "using TraitWorld, NTypes, NUse, NMem, NUseMem"); stdout = devnull, stderr = devnull))
fails = String[]
for k in ("session", "after", "before", "written", "both")
    b = IOBuffer(); p = run(pipeline(ignorestatus(cmd("$D/images.jl", k)); stdout = b, stderr = devnull)); s = String(take!(b))
    good = success(p) && !occursin("WRONG", s) && occursin("right", s); println(good ? "PASS " : "FAIL ", k); good || (println("    ", replace(rstrip(s), "\n" => "\n    ")); push!(fails, k))
end
isempty(fails) || (println("n211_field_bound_images: FAILED: ", join(fails, ", ")); exit(1))
println("n211_field_bound_images: OK")
