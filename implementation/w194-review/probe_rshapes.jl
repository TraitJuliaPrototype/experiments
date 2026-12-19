# W-194 review (E-624): each shape of rshapes.jl, plainly and as a trimmed build's queue, in a process of its own under
# 3 GB and 90 s (../w194/guard.jl), with the queue's report of named instances (`JULIA_NAMED_INSTANCES_REPORT`, on a
# tree that has it). One line per run; each run's whole output in logs/rshapes-<label>/.
#     julia --startup-file=no probe_rshapes.jl <label> [shape ...]
include(joinpath(@__DIR__, "..", "w194", "guard.jl"))
const J = joinpath(Sys.BINDIR, Base.julia_exename())
label = ARGS[1]
shapes = length(ARGS) > 1 ? ARGS[2:end] : ["chains", "three", "twosite", "swap", "intmut", "unionmut", "roots", "nsig", "deep"]
secs = parse(Int, get(ENV, "RLIMIT", "90"))
dir = joinpath(@__DIR__, "logs", "rshapes-$label"); mkpath(dir)
println("# probe_rshapes ", label, ": julia ", Base.GIT_VERSION_INFO.commit_short, " ", gethostname(), " load ",
        join(split(read("/proc/loadavg", String))[1:3], " "), "; limits 3000 MB, ", secs, " s")
# CLOSED=1: each run is a process of a trimmed build (`--trim=safe --experimental`), where a closed build's rules of
# inference hold (`closed_process()`); the queue runs as a trimmed build's (TRIM_SAFE)
closed = get(ENV, "CLOSED", "0") == "1"
jflags = closed ? `--trim=safe --experimental` : ``
for mode in (closed ? ("closed",) : ("plain", "trim")), shape in shapes
    log = joinpath(dir, "$mode-$shape.log")
    cmd = addenv(`$J --startup-file=no $jflags $(joinpath(@__DIR__, "rshapes.jl")) $shape $(mode == "plain" ? "" : "trim")`,
                 "JULIA_NAMED_INSTANCES_REPORT" => "1")
    status, peak, dt, out = guarded(cmd; rss_mb = 3000, seconds = secs, log)
    m = match(r"(\d+) instances of its methods", out)
    named = followed = left = 0
    for r in eachmatch(r"named instances: (\d+), followed (\d+), left unresolved (\d+)", out)
        named += parse(Int, r[1]); followed += parse(Int, r[2]); left += parse(Int, r[3])
    end
    v = match(r"the verifier: ([^\n]*)", out)
    println(rpad("$mode $shape", 16), rpad(string(status), 8), lpad(round(dt, digits = 1), 6), " s, peak ", lpad(peak, 5),
            " MB, ", m === nothing ? "-" : m[1], " instances; named ", named, ", followed ", followed, ", left ", left,
            v === nothing ? "" : "; verifier: " * first(v[1], 100))
    flush(stdout)
end
