# W-194 (E-619, p1): each shape of shapes.jl, plainly and as a trimmed build's queue, in a process of its own under
# 3 GB and 120 s (guard.jl), with the queue's report of named instances (`JULIA_NAMED_INSTANCES_REPORT`, on a tree
# that has it). One line per run: the guard's verdict, the time, the peak, the method's instances afterwards, and the
# report's line "named instances: n, followed f, left unresolved l". Each run's whole output: logs/shapes-<label>/.
#     julia --startup-file=no probe_shapes.jl <label> [shape ...]
include(joinpath(@__DIR__, "guard.jl"))
const J = joinpath(Sys.BINDIR, Base.julia_exename())
label = ARGS[1]
shapes = length(ARGS) > 1 ? ARGS[2:end] : ["len", "len8", "len64", "nest", "ref", "union", "val", "mutual", "vararg"]
dir = joinpath(@__DIR__, "logs", "shapes-$label"); mkpath(dir)
println("# probe_shapes ", label, ": julia ", Base.GIT_VERSION_INFO.commit_short, " ", gethostname(), " load ",
        join(split(read("/proc/loadavg", String))[1:3], " "))
for mode in ("plain", "trim"), shape in shapes
    log = joinpath(dir, "$mode-$shape.log")
    cmd = addenv(`$J --startup-file=no $(joinpath(@__DIR__, "shapes.jl")) $shape $(mode == "trim" ? "trim" : "")`,
                 "JULIA_NAMED_INSTANCES_REPORT" => "1")
    status, peak, dt, out = guarded(cmd; rss_mb = 3000, seconds = 120, log)
    m = match(r"(\d+) instances of its methods", out)
    # (a queue per world and per round: the report's lines summed)
    named = followed = left = 0
    for r in eachmatch(r"named instances: (\d+), followed (\d+), left unresolved (\d+)", out)
        named += parse(Int, r[1]); followed += parse(Int, r[2]); left += parse(Int, r[3])
    end
    println(rpad("$mode $shape", 14), rpad(string(status), 8), lpad(round(dt, digits = 1), 6), " s, peak ", lpad(peak, 5),
            " MB, ", m === nothing ? "-" : m[1], " instances; named ", named, ", followed ", followed, ", left ", left)
    flush(stdout)
end
