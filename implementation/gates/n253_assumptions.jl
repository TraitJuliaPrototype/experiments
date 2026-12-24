# Gate (the user, 2026-12-23, "the ability to encode assumptions"; findings 641, 642; stage chk1): `@assume f(x)::T` in fully typed packages with
# images. Their verdicts pass and are kept; the assumptions are listed across packages, and counted where a module's check is reported;
# a wrong one raises where it stands and names itself; a later package that adds a method for its own type to each assumed function ends no
# code and no verdict of theirs; `check_assumptions` finds a member with no method and a result of another type, and says what it cannot tell.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n253_assumptions.jl      (packages and program: ../chk1/pkgs, ../chk1/n253.jl)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "chk1")
const T = mktempdir(); const ENVS = ("JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$D/pkgs:$(joinpath(@__DIR__, "..", "ne10"))/prefs-on:@stdlib")
cmd(a...) = addenv(`$J --startup-file=no --project=$P $a`, ENVS...)
run(pipeline(ignorestatus(cmd("-e", "using TraitWorld, ACaller, ALater")); stdout = devnull, stderr = devnull))
b = IOBuffer(); p = run(pipeline(ignorestatus(cmd("$D/n253.jl")); stdout = b, stderr = b)); s = String(take!(b))
n = count(startswith("right"), split(s, '\n'))
success(p) && !occursin("WRONG", s) && n == 14 || (println(last(s, 6000)); println("n253: FAILED ($n of 14)"); exit(1))
# The trimmed program (../chk1/trimmed.jl): it builds with no error, prints its session's output, and the wrong assumption raises in it.
const LIBD = normpath(joinpath(Sys.BINDIR, "..", "lib")); const DRIVER = normpath(joinpath(Sys.BINDIR, "..", "..", "test", "trimming", "juliac-buildscript.jl"))
sys(a...) = addenv(`$J -t 1 -J $LIBD/julia/sys.so --startup-file=no --history-file=no --project=$P $a`, ENVS..., "JULIA_PKG_OFFLINE" => "true")
o = joinpath(T, "trimmed-o.a"); exe = joinpath(T, "trimmed"); b = IOBuffer()
run(pipeline(ignorestatus(sys("-e", "using ACaller")); stdout = devnull, stderr = devnull))
p = run(pipeline(ignorestatus(sys(split("--output-o $o --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $D/trimmed.jl --output-exe true")...)); stdout = b, stderr = b)); s = String(take!(b))
success(p) && isfile(o) || (println(last(s, 6000)); println("n253: FAILED (the trimmed build)"); exit(1))
flags = split(read(`$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`, String))
run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIBD -L$LIBD/julia -Wl,-rpath,$LIBD -Wl,-rpath,$LIBD/julia $flags -ljulia-internal`)
out(c, err = nothing) = (b = IOBuffer(); p = run(pipeline(ignorestatus(c); stdout = b, stderr = something(err, b))); (p.exitcode, String(take!(b))))
main(a...) = cmd("-e", "include(ARGS[1]); exit(main(ARGS[2:end]))", "$D/trimmed.jl", a...)
good, bad, sgood, sbad = out(`$exe`), out(`$exe a b`), out(main(), devnull), out(main("a", "b"), devnull)     # (a session may say on stderr that it compiles)
good == sgood && bad == sbad && good[1] == 0 && bad[1] == 3 && occursin("raises: fill(1, length(v))::Vector{T}", bad[2]) || (println((good, bad, sgood, sbad)); println("n253: FAILED (the binary)"); exit(1))
println("n253: OK (14 checks, and a trimmed program that keeps the assertion)")
