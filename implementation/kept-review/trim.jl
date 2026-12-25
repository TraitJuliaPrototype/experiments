# trim.jl <program.jl>...: each program built with `--trim=safe` by juliac's own driver (as the gate n118), its binary's output against its session's
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl"); const LIB = normpath(joinpath(Sys.BINDIR, "..", "lib"))
const PROJ = Base.active_project()
const dir = mktempdir(); const FLAGS = split(readchomp(`$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`))
function build(f, name)
    o = joinpath(dir, "$name-o.a"); exe = joinpath(dir, name); out = IOBuffer()
    p = run(pipeline(ignorestatus(`timeout 600 $J -J $(joinpath(LIB, "julia", "sys.so")) --project=$PROJ --startup-file=no --history-file=no --output-o $o
        --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $f --output-exe true`); stdout = out, stderr = out))
    log = String(take!(out)); p.exitcode == 0 || return p.exitcode, log, nothing
    run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIB -L$(joinpath(LIB, "julia")) -Wl,-rpath,$LIB -Wl,-rpath,$(joinpath(LIB, "julia")) $FLAGS -ljulia-internal`)
    return 0, log, exe
end
function runs(cmd)
    out = IOBuffer(); p = run(pipeline(ignorestatus(cmd); stdout = out, stderr = out)); return p.exitcode, String(take!(out))
end
function one(f)
    name = basename(f)[1:end-3]; (c, log, exe) = build(f, name)
    out = IOBuffer(); println(out, "== $name: build ", c == 0 ? "accepted" : "refused ($c)")
    get(ENV, "LOG", "") == "1" && println(out, log)
    c == 0 || println(out, first(replace(log, r"\n+" => "\n    "), 1500))
    for args in ([], ["a"])
        s = runs(`$J --startup-file=no --project=$PROJ $f $args`); c == 0 || (println(out, "   session ", args, ": ", s[1], " ", repr(first(s[2], 200))); continue)
        b = runs(`$exe $args`); println(out, s == b ? "   same " : "   DIFFERENT ", args, ": session ", s[1], " ", repr(first(s[2], 300)), s == b ? "" : "\n      binary $(b[1]) $(repr(first(b[2], 600)))")
    end
    print(String(take!(out)))
end
asyncmap(one, ARGS; ntasks = 6)
