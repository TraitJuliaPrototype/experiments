# target.jl <directory>: the target session's program with the trial in the session's compiler and in the build's: the first check of the session, the second
# after its code is dropped (nothing left to compile in the compiler), the build. Run in a directory with visit1.csv
const BUILT = ENV["MEM"] == "built"          # (part 2: the rule is in the compiler)
BUILT || include(joinpath(@__DIR__, "trial.jl"))
t0 = time(); include(joinpath(@__DIR__, "programs", "target.jl")); println("load ", round(time() - t0; digits = 2), " s")
const TW = TraitWorld
check() = (t = time(); r = fully_typed(main, (Vector{String},)); println("CHECK ", isfullytyped(r) ? "fully typed" : "REFUSED", " ", round(time() - t; digits = 2), " s"); isfullytyped(r) || show(stdout, MIME("text/plain"), r); println())
# (the trial's list of the frames read is emptied with the kept checks: `live` would begin with the last check's notes)
drop() = (TW._drop_kept_checks!(); BUILT || empty!(Core.Compiler.MEMS.all))
check(); drop(); check(); drop(); check()
get(ENV, "BUILD", "1") == "1" || exit()
BUILT || @eval TraitWorld _juliac_buildscript() = $(joinpath(@__DIR__, "driver", "juliac-buildscript.jl"))
out = joinpath(ARGS[1], "decay-$(ENV["MEM"])")
# (the build's log, which the library throws away)
@eval TraitWorld _say_needs(out::String) = cp(joinpath(LOGDIR[], "build.log"), out * ".log"; force = true)
@eval TraitWorld const LOGDIR = Ref("")
@eval TraitWorld mktempdir(; kw...) = LOGDIR[] = Base.mktempdir(; kw...)
t = time(); Base.invokelatest(make_executable, main, out); println("BUILD ", round(time() - t; digits = 2), " s, size ", filesize(out))
for f in ("visit1.csv", "visit2.csv", "wrong.csv", "none.csv")
    a = IOBuffer(); p = run(pipeline(ignorestatus(`$out $f`); stdout = a, stderr = a)); println("BINARY $f exit ", p.exitcode, "\n", String(take!(a)))
    f in ("visit1.csv", "visit2.csv") && println("pictures ", readchomp(`cksum hist.png fit.png`))
    println("SESSION $f"); println("returns ", main([f]))
    f in ("visit1.csv", "visit2.csv") && println("pictures ", readchomp(`cksum hist.png fit.png`))
end
