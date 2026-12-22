# Gate (finding 384; traits §14.1, "the check leaves nothing in the world"): where an image leaves out a method's
# instances at a stand-in, the list it keeps has the layout Julia's own insertion relies on (gf.c,
# `jl_specializations_get_linfo_`): the instances whose type has a hash at the front and in the index, those with none
# (a `Union` in the type) at the back and not in it, an empty place between. Each program runs in a process of its own,
# with a depot of its own, on the packages in `../m384/pkgs`:
# - `table.jl`: each shape of a pruned list as loaded, its lookups, then 80 insertions of both kinds; nothing lost,
#   nothing made twice;
# - `crash.jl`: the index grows after an insertion with no hash (a segmentation fault where the layout is wrong);
# - `stale.jl`: a callee defined again reaches a caller compiled in the image (else the caller keeps the old value);
# - `nohash.jl`: a list with no hashed instance is written (else the queue's memory is overwritten: the writing process
#   aborts or hangs);
# - `second.jl`: a second image that adds instances to the first one's lists; the walk (`../m384/layout.jl`) over every
#   method of the session finds no fault after each load;
# - `library.jl`, `library2.jl`: the last two shapes in fully typed packages, whose check makes the stand-ins, and the walk.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n160_pruned_instances_layout.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const M = joinpath(@__DIR__, "..", "m384")
include(joinpath(@__DIR__, "..", "w194", "guard.jl"))
const PROJ = dirname(Base.active_project())
depot = mktempdir()
paths = join([depot; filter(!isempty, DEPOT_PATH)], ":")
fails = String[]
function program(file, want...; library = false, seconds = 300)
    cmd = addenv(library ? `$J --startup-file=no --project=$PROJ $(joinpath(M, file))` : `$J --startup-file=no $(joinpath(M, file))`,
                 "JULIA_DEPOT_PATH" => paths, "JULIA_LOAD_PATH" => "@:@stdlib:" * joinpath(M, "pkgs"), "JULIA_PKG_OFFLINE" => "true")
    status, peak, dt, out = guarded(cmd; rss_mb = 6000, seconds)
    bad = String[]
    status === :ok || push!(bad, "$status after $(round(dt, digits = 1)) s")
    for w in want; occursin(w, out) || push!(bad, "no \"$(w isa Regex ? w.pattern : w)\""); end
    occursin("WRONG", out) && push!(bad, "a wrong answer")
    for m in eachmatch(r"^.*?: \d+ methods, \d+ with a list, (\d+) with a fault"m, out)
        m[1] == "0" || push!(bad, m.match)
    end
    println(isempty(bad) ? "PASS " : "FAIL ", file, " (", round(dt, digits = 1), " s)", isempty(bad) ? "" : ": " * join(bad, "; "))
    isempty(bad) || (foreach(l -> println("      ", first(l, 200)), first(filter(l -> occursin(r"signal|WRONG|fault|corrupt|invalid", l), split(out, '\n')), 6)); push!(fails, file))
end
program("table.jl", "TABLE: OK")
program("crash.jl", "no crash")
program("stale.jl", "caller(1) = 2  right")
program("nohash.jl", r"\+80: 82 instances, .*right"; seconds = 120)
program("second.jl", "Pm384 loaded: ", "Qm384 loaded: ", "u1 hashed, u2 many, u3 mixed")
program("library.jl", "Lm384 loaded: ", "= 100  right"; library = true)
program("library2.jl", "total = 3", r"Tagged/2: n*\.+n+ *$"m; library = true, seconds = 200)
isempty(fails) || (println("n160_pruned_instances_layout: FAILED: ", join(fails, ", ")); exit(1))
println("n160_pruned_instances_layout: OK")
