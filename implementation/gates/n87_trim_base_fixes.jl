# Gate (W-192 FT-6, the design's rule 21: fixes where Base's own code is untyped; open issues 271, 272; compiler §7.6):
# three programs build under `--trim=safe` with 0 errors, and each binary prints what the same program prints in a
# session (stdout and stderr to files):
# - Base's default `show` at a struct with no `show` of its own, printed, shown, made a string and a `repr`: the build
#   compiles it per type, each field read with its declared type (on the head before FT-6: 14 errors);
# - `@sync` over `@spawn` and `@async`, and a failing task's `CompositeException`: `@sync` keeps its tasks typed
#   (open issue 271; on the head before FT-6: 2 errors, `wait` at `Any` in `sync_end`);
# - `atexit` hooks of zero and one argument: the program ends by Julia's exit path, which runs them, then the
#   finalizers (C-171; on the head before FT-6 the binary printed neither hook's line).
# The programs: ../ft6/prog/{show_default,sync,atexit}.jl.
#     julia n87_trim_base_fixes.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const LIB = normpath(joinpath(Sys.BINDIR, "..", "lib"))
const PROGS = let p = joinpath(@__DIR__, "..", "ft6", "prog"); isdir(p) ? p : joinpath(@__DIR__, "..", "prog") end
dir = mktempdir()
function build(name, f)
    o = joinpath(dir, "$name-o.a"); exe = joinpath(dir, name)
    out = IOBuffer()
    p = run(pipeline(ignorestatus(`$J -J $(joinpath(LIB, "julia", "sys.so")) --startup-file=no --history-file=no --output-o $o
                                   --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $f
                                   --output-exe true`); stdout = out, stderr = out))
    log = String(take!(out))
    p.exitcode == 0 || return nothing, log
    flags = split(readchomp(`$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`))
    run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIB -L$(joinpath(LIB, "julia"))
         -Wl,-rpath,$LIB -Wl,-rpath,$(joinpath(LIB, "julia")) $flags -ljulia-internal`)
    return exe, log
end
function outputs(cmd)
    o, e = joinpath(dir, "out"), joinpath(dir, "err")
    p = run(pipeline(ignorestatus(cmd); stdout = o, stderr = e))
    return (p.exitcode, read(o, String), read(e, String))
end
fails = String[]
for name in ("show_default", "sync", "atexit")
    f = joinpath(PROGS, "$name.jl")
    sess = outputs(`$J --startup-file=no --threads=2 $f`)
    exe, log = build(name, f)
    m = match(r"Trim verify finished with (\d+) errors", log)
    if exe === nothing
        push!(fails, "$name: the build failed: $(m === nothing ? "" : m.match)")
        println(join(first(split(log, '\n'), 30), '\n'))
        continue
    end
    m === nothing || m[1] == "0" || push!(fails, "$name: $(m[1]) errors")
    bin = outputs(addenv(`$exe`, "JULIA_NUM_THREADS" => "2"))
    bin == sess || push!(fails, "$name: the binary prints $(repr(bin)), the session $(repr(sess))")
    println(name, ": ", bin == sess ? "the same output" : "another output")
end
isempty(fails) || (foreach(println, fails); error("n87_trim_base_fixes: $(length(fails)) failures"))
println("n87_trim_base_fixes: OK")
