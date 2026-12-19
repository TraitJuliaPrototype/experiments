# w197 (W-197, E-635): the library's check of Base's number types at Base's declared `Equatable` and `Comparable`
# (the members a trimmed build's queue checks), asked of the library's hook in this process; with BUILD_CHECKS=1 run
# after the build script's replacements of Base (`juliac-trim-base.jl`, `juliac-trim-stdlib.jl`) are included, as in
# a build's process after its program's load.
#     julia --project=<TraitWorld> basechecks.jl
using TraitWorld
if get(ENV, "BUILD_CHECKS", "0") == "1"
    d = joinpath(Sys.BINDIR, "..", "..", "test", "trimming")
    include(joinpath(d, "juliac-trim-base.jl")); include(joinpath(d, "juliac-trim-stdlib.jl"))
    println("the build script's replacements included")
end
ints = (Int8, Int16, Int32, Int64, Int128, UInt8, UInt16, UInt32, UInt64, UInt128)
Ts = Any[ints..., Float16, Float32, Float64, BigInt, BigFloat, (Rational{T} for T in ints)..., Rational{BigInt}]
nf = 0
for X in (Base.Equatable, Base.Comparable), T in Ts
    r = try
        Base.invokelatest(TraitWorld._member_hook, T, X); "passed"
    catch e
        global nf += 1
        "failed: " * first(replace(sprint(showerror, e), '\n' => ' '), 400)
    end
    println("basecheck: ", T, " at ", X, ": ", r)
end
println("basechecks: ", 2 * length(Ts), " checks, ", nf, " failed")
