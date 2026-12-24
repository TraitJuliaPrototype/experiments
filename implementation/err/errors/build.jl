# julia --project build.jl <outdir> <function …>: the binaries of `cases.jl`'s programs
using TraitWorld
include(joinpath(@__DIR__, "cases.jl"))
out = ARGS[1]; mkpath(out)
const all_handlers, uncaught = Cases.all, Cases.uncaught
driver(f, name) = (file = joinpath(out, name * ".jl"); write(file, "include($(repr(joinpath(@__DIR__, "cases.jl"))))\nmain(args::Vector{String}) = Cases.$f(args)\n"); file)
for f in ARGS[2:end]
    m = Module(Symbol(f)); 
    include(driver(f, f))
    t = @elapsed Base.invokelatest(make_executable, Base.invokelatest(getglobal, Main, :main), joinpath(out, f))
    println("BUILT ", f, " ", filesize(joinpath(out, f)), " bytes ", round(t; digits = 1), " s")
end
