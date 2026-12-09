# FT-6b: FT-6s probes (../ft6/prog/): each program (or those named) as a trimmed build under `--trim=safe` with juliac's driver,
# as gate n78 builds one: the verifier's count, its errors, and the binary's output (stdout and stderr to files)
# against the same program run in a session (`julia prog.jl`). Run with the tree's julia:
#     julia trimprobe.jl <label> [programs…]          -> logs/probe-<label>.log
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = get(ENV, "DRIVER", joinpath(TREE, "test", "trimming", "juliac-buildscript.jl"))
const LIB = normpath(joinpath(Sys.BINDIR, "..", "lib"))
const H = @__DIR__
label = ARGS[1]
progs = length(ARGS) > 1 ? ARGS[2:end] : [splitext(f)[1] for f in sort(readdir(joinpath(H, "..", "ft6", "prog"))) if endswith(f, ".jl")]
dir = mktempdir()
logf = open(joinpath(H, "logs", "probe-$label.log"), "w")
say(xs...) = (println(logf, xs...); println(xs...); flush(logf))
say("# FT-6 probes $label: julia ", Base.GIT_VERSION_INFO.commit_short, " (", TREE, "), driver ", DRIVER, ", node ", gethostname(),
    ", load ", readchomp(`cut -d' ' -f1-3 /proc/loadavg`), ", ", Libc.strftime(time()))
function build(name, f)
    o = joinpath(dir, "$name-o.a"); exe = joinpath(dir, name)
    out = IOBuffer()
    t = time()
    p = run(pipeline(ignorestatus(`$J -J $(joinpath(LIB, "julia", "sys.so")) --startup-file=no --history-file=no --output-o $o
                                   --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $f
                                   --output-exe true`); stdout = out, stderr = out))
    log = String(take!(out))
    write(joinpath(H, "logs", "probe-$label-$name.build.log"), log)
    p.exitcode == 0 || return nothing, log, time() - t
    flags = split(readchomp(`$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`))
    run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIB -L$(joinpath(LIB, "julia"))
         -Wl,-rpath,$LIB -Wl,-rpath,$(joinpath(LIB, "julia")) $flags -ljulia-internal`)
    return exe, log, time() - t
end
function outputs(cmd)
    o, e = joinpath(dir, "out"), joinpath(dir, "err")
    p = run(pipeline(ignorestatus(cmd); stdout = o, stderr = e))
    return (p.exitcode, read(o, String), read(e, String))
end
fails = 0
for name in progs
    f = joinpath(H, "..", "ft6", "prog", "$name.jl")
    sess = outputs(`$J --startup-file=no --threads=2 $f`)
    exe, log, dt = build(name, f)
    m = match(r"Trim verify finished with (\d+) errors, (\d+) warnings", log)
    # the verifier prints nothing where it finds nothing (gate n78 reads it so)
    nerr = m === nothing ? "0" : m[1]
    say("## ", name, ": ", m === nothing ? "the verifier printed nothing: 0 errors, 0 warnings" : m.match, " (", round(dt; digits = 1), " s)")
    for l in split(log, '\n')
        startswith(l, "Verifier error #") && say("  ", first(l, 300))
    end
    if exe === nothing
        say("  BUILD FAILED"); global fails += 1
        say(join(last(split(log, '\n'), 15), "\n"))
        continue
    end
    bin = outputs(addenv(`$exe`, "JULIA_NUM_THREADS" => "2"))
    same = bin == sess
    say("  session: ", repr(sess))
    say("  binary:  ", repr(bin), same ? "  (the same)" : "  DIFFERS")
    (nerr == "0" && same) || (global fails += 1)
end
say("# ", fails, " of ", length(progs), " programs with errors or another output")
close(logf)
