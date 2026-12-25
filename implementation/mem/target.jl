# target.jl <directory>: the target session's program with the trial in the session's compiler and in the build's: the first check of the session, the second
# after its code is dropped (nothing left to compile in the compiler), the build. Run in a directory with visit1.csv
include(joinpath(@__DIR__, "trial.jl"))
t0 = time(); include(joinpath(@__DIR__, "programs", "target.jl")); println("load ", round(time() - t0; digits = 2), " s")
const TW = TraitWorld
check() = (t = time(); r = fully_typed(main, (Vector{String},)); println("CHECK ", isfullytyped(r) ? "fully typed" : "REFUSED", " ", round(time() - t; digits = 2), " s"); isfullytyped(r) || show(stdout, MIME("text/plain"), r); println())
check(); TW._drop_kept_checks!(); check(); TW._drop_kept_checks!(); check()
get(ENV, "BUILD", "1") == "1" || exit()
@eval TraitWorld _juliac_buildscript() = $(joinpath(@__DIR__, "driver", "juliac-buildscript.jl"))
out = joinpath(ARGS[1], "decay-$(ENV["MEM"])")
# (the build's log, which the library throws away)
@eval TraitWorld _say_needs(out) = cp(joinpath(LOGDIR[], "build.log"), out * ".log"; force = true)
@eval TraitWorld const LOGDIR = Ref("")
@eval TraitWorld mktempdir(; kw...) = LOGDIR[] = Base.mktempdir(; kw...)
t = time(); Base.invokelatest(make_executable, main, out); println("BUILD ", round(time() - t; digits = 2), " s, size ", filesize(out))
for f in ("visit1.csv", "visit2.csv", "wrong.csv", "none.csv")
    a = IOBuffer(); p = run(pipeline(ignorestatus(`$out $f`); stdout = a, stderr = a)); println("BINARY $f exit ", p.exitcode, "\n", String(take!(a)))
    f in ("visit1.csv", "visit2.csv") && println("pictures ", bytes2hex(open(TW.SHA.sha256, "hist.png"))[1:12], " ", bytes2hex(open(TW.SHA.sha256, "fit.png"))[1:12])
    println("SESSION $f"); println("returns ", main([f]))
    f in ("visit1.csv", "visit2.csv") && println("pictures ", bytes2hex(open(TW.SHA.sha256, "hist.png"))[1:12], " ", bytes2hex(open(TW.SHA.sha256, "fit.png"))[1:12])
end
