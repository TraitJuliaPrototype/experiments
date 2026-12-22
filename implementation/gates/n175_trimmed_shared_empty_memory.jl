# Gate (findings 401, 430): a trimmed program with a method whose instances all have a type with no hash (a `Union` among
# the arguments) runs. Such a method's index is Julia's shared empty memory; where the image's pruning puts the method's
# own index in its place (`staticdata.c`, `jl_prune_idset` on a method), every user of the shared object in the binary
# (the dispatch cache of a new table among them) reads that index, and the program crashes at its start.
# The program is `../m384-review/trimmed.jl` (TRIM_V=1: the crash; TRIM_V=4, the control, is run with N175_CONTROL=1).
#     julia n175_trimmed_shared_empty_memory.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const ROOT = normpath(Sys.BINDIR, "..", "..")
const LIB = joinpath(ROOT, "usr", "lib"); const P = joinpath(@__DIR__, "..", "m384-review", "trimmed.jl")
const V = get(ENV, "N175_CONTROL", "") == "1" ? 4 : 1
dir = mktempdir(); a = joinpath(dir, "p.a"); exe = joinpath(dir, "p")
env = ("TRIM_V" => string(V), "JULIA_DEPOT_PATH" => joinpath(dir, "depot") * ":")
build = addenv(`$J -t 1 -J $(joinpath(LIB, "julia", "sys.so")) --startup-file=no --history-file=no --output-o $a --output-incremental=no
    --strip-ir --strip-metadata --experimental --trim=safe $(joinpath(ROOT, "test", "trimming", "juliac-buildscript.jl")) $P --output-exe true`, env...)
run(pipeline(build; stdout = devnull, stderr = devnull))
flags = replace(readchomp(`$J --startup-file=no $(joinpath(ROOT, "usr", "share", "julia", "julia-config.jl")) --ldflags --ldlibs`), '\n' => ' ')
run(`sh -c "cc -o $exe -Wl,--whole-archive $a -Wl,--no-whole-archive -lm -L$LIB -L$LIB/julia -Wl,-rpath,$LIB -Wl,-rpath,$LIB/julia $flags -ljulia-internal"`)   # `flags` is quoted for a shell
out = joinpath(dir, "out"); p = run(pipeline(ignorestatus(`timeout -s KILL 60 $exe`); stdout = out, stderr = out)); s = read(out, String)
ok = success(p) && occursin("the shared empty memory: Memory{Any} of 0", s)
ok || println(first(s, 600))
println("n175_trimmed_shared_empty_memory: ", ok ? "OK" : "FAILED (exit $(p.exitcode), signal $(p.termsignal))"); ok || exit(1)
