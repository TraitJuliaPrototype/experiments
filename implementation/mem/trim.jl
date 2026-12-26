# trim.jl <program.jl>...: ../kept-review/trim.jl with the trial (MEM) in the build (MEM=built: no trial, the rule is in the compiler): each program built with `--trim=safe`, its binary against its session. MEMLOG=1 prints the trial's lines
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = haskey(ENV, "DRIVER") ? ENV["DRIVER"] : get(ENV, "MEM", "") == "built" ? joinpath(TREE, "test", "trimming", "juliac-buildscript.jl") : joinpath(@__DIR__, "driver", "juliac-buildscript.jl"); const LIB = normpath(joinpath(Sys.BINDIR, "..", "lib"))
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
    out = IOBuffer(); p = run(pipeline(ignorestatus(cmd); stdout = out, stderr = out)); return p.termsignal == 0 ? p.exitcode : -p.termsignal, String(take!(out))
end
function one(f)
    name = basename(f)[1:end-3]; (c, log, exe) = build(f, name)
    out = IOBuffer(); println(out, "== $name: build ", c == 0 ? "accepted" : "refused ($c)")
    get(ENV, "LOG", "") == "1" && println(out, log)
    c == 0 && println(out, "   size ", filesize(exe))
    get(ENV, "MEMLOG", "") == "1" && foreach(l -> println(out, "   ", first(l, 600)), filter(l -> occursin(r"^(MEM|NONOTES|NOTREAD|TRIP)", l), split(log, '\n')))
    c == 0 || println(out, first(replace(log, r"\n+" => "\n    "), parse(Int, get(ENV, "MAXLOG", "1500"))))
    for args in ([], ["a"])
        s = runs(`$J --startup-file=no --project=$PROJ $f $args`); c == 0 || (println(out, "   session ", args, ": ", s[1], " ", repr(first(s[2], 200))); continue)
        b = runs(`$exe $args`); 
        if get(ENV, "BLOCKS", "") == "1"          # (many programs in one file, many.jl: each one's lines)
            blocks(t) = Dict(first(split(x, '\n'; limit = 2)) => x for x in split(t, r"^(?=G\d+$)"m) if startswith(x, 'G'))
            x, y = blocks(s[2]), blocks(b[2]); bad = sort!([k for k in keys(x) if get(y, k, "") != x[k]])
            println(out, "PROGRAMS ", length(x), " raised in the session ", count(contains("RAISED"), values(x)), " DIFFER ", length(bad), " args ", length(args), " ", join(bad, ",")); continue
        end
        println(out, s == b ? "   same " : "   DIFFERENT ", args, ": session ", s[1], " ", repr(first(s[2], 300)), s == b ? "" : "\n      binary $(b[1]) $(repr(first(b[2], 600)))")
    end
    print(String(take!(out)))
end
asyncmap(one, ARGS; ntasks = 6)
