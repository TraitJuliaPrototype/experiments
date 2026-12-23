# Gate (compiler §5.6; findings 510, 501): n223's callers in package images, compiled where no membership holds; the family and
# the element's membership in other images, or in the session, in every order. Programs: `../m510/images.jl`, `../m510/pkgs`; the
# images go to a depot of the gate's own.
#     julia --project=<TraitWorld> n224_absence_images.jl          fails on cbae4ae030 (signal 4)
# Then (findings 579, 580) `../t561/absence.jl`: every way a membership comes about, in the session and through images: the code that rests on its absence ends,
# and no other code does. On 254584c9ce no answer is wrong, and code that nothing touched is dropped at every load.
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
const A = joinpath(@__DIR__, "..", "t561", "absence.jl"); const AP = mktempdir()
acmd(a...) = addenv(`$J --startup-file=no --project=$P $a`, "JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$AP:@stdlib")
run(acmd(A, "write", AP)); run(pipeline(acmd("-e", "using AbsT, AbsU, AbsV, AbsJ"); stdout = devnull, stderr = devnull))
for k in ("session", "images AbsU late", "images AbsU AbsJ", "images AbsJ AbsU", "images AbsU AbsV late", "images AbsU late AbsV", "images AbsU AbsJ AbsV")
    b = IOBuffer(); p = run(pipeline(ignorestatus(acmd(A, split(k)...)); stdout = b, stderr = devnull)); s = String(take!(b))
    good = success(p) && occursin(", wrong 0,", s) && occursin("dropped 0\n", s); println(good ? "PASS " : "FAIL ", k); good || (println("    ", replace(rstrip(s), "\n" => "\n    ")); push!(fails, k))
end
# Finding 621 (`../t561/review/held.jl`): an instance valid in the session proves an absence to the loader only where its edge names a pair, and an edge that names
# a pair is made only where the pair is absent. On 4f9b7114ca 6 of 14 rows are wrong where code of the session, or of an image, rests on the edge.
const H = joinpath(@__DIR__, "..", "t561", "review", "held.jl"); const HP = mktempdir()
hcmd(a...) = addenv(`$J --startup-file=no --project=$P $a`, "JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$HP:@stdlib")
run(hcmd(H, "write", HP)); run(pipeline(hcmd("-e", "using HeldT, HeldU, HeldJ; using HeldV"); stdout = devnull, stderr = devnull))
for k in ("J U", "J warm U", "late warm U", "V U", "U J")
    b = IOBuffer(); p = run(pipeline(ignorestatus(hcmd(H, split(k)...)); stdout = b, stderr = devnull)); s = String(take!(b))
    good = success(p) && occursin("  wrong 0 of", s); println(good ? "PASS " : "FAIL ", "held ", k); good || (println("    ", replace(rstrip(s), "\n" => "\n    ")); push!(fails, "held " * k))
end
# Finding 625 (`../t561/review/vcall.jl`): the loader's check of a call with two matches asks which methods added since meet it in the world it verifies for. Asked in
# the loading code's older world, a type and its method that came with the image loaded before were missed: old code, a wrong answer. Fails on 09a15b530a too.
const V = joinpath(@__DIR__, "..", "t561", "review", "vcall.jl"); const VP = mktempdir()
vcmd(a...) = addenv(`$J --startup-file=no --project=$P $a`, "JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$VP:@stdlib")
run(vcmd(V, "write", VP)); run(pipeline(vcmd("-e", "using VcT, VcU, VcJ"); stdout = devnull, stderr = devnull))
for k in ("J U", "U J")
    b = IOBuffer(); p = run(pipeline(ignorestatus(vcmd(V, split(k)...)); stdout = b, stderr = devnull)); s = String(take!(b))
    good = success(p) && occursin(": wrong 0 of", s); println(good ? "PASS " : "FAIL ", "vcall ", k); good || (println("    ", replace(rstrip(s), "\n" => "\n    ")); push!(fails, "vcall " * k))
end
isempty(fails) || (println("n224_absence_images: FAILED: ", join(fails, ", ")); exit(1))
println("n224_absence_images: OK")
