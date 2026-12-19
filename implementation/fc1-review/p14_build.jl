# fc1-review p14 (E-613, the addendum): prog/multi.jl as a trimmed binary (a plain build, the n99 driver): what the
# verifier names, and what the binary prints with one argument (the branch whose result is "one") and with two.
#     julia p14_build.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const LIB = normpath(joinpath(Sys.BINDIR, "..", "lib"))
println("# p14: julia ", Base.GIT_VERSION_INFO.commit_short)
dir = mktempdir()
o = joinpath(dir, "multi-o.a"); exe = joinpath(dir, "multi")
out = IOBuffer()
p = run(pipeline(ignorestatus(`$J -J $(joinpath(LIB, "julia", "sys.so")) --startup-file=no --history-file=no --output-o $o
                               --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $DRIVER
                               $(joinpath(@__DIR__, "prog", "multi.jl")) --output-exe true`); stdout = out, stderr = out))
log = String(take!(out))
println("build exit ", p.exitcode)
for l in split(log, '\n')
    occursin(r"Trim verify|write|asserted|error"i, l) && println("    ", first(l, 300))
end
if p.exitcode == 0
    flags = split(readchomp(`$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`))
    run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIB -L$(joinpath(LIB, "julia"))
         -Wl,-rpath,$LIB -Wl,-rpath,$(joinpath(LIB, "julia")) $flags -ljulia-internal`)
    for args in (["a"], ["a", "b"])
        f = joinpath(dir, "out")
        q = run(pipeline(ignorestatus(`$exe $args`); stdout = f, stderr = f))
        println("binary with ", length(args), " argument(s): exit ", q.exitcode, "; ", first(replace(read(f, String), r"\s+" => " "), 300))
    end
end
println("p14: done")
