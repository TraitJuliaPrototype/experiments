# The instances the original's own tests use: the tests run on the module, then each method's specializations at concrete types.
#     SETTING=off julia instances.jl <piece> <file[,file…]> <module path[,…]> <out file> <test wanted files…>
using TraitWorld
include("paths.jl"); include("testenv.jl")
piece, files, mods, out = ARGS
for f in split(files, ',')
    Base.with_logger(() -> include(joinpath(@__DIR__, piece, f)), Base.CoreLogging.NullLogger())
end
piece == "toml" && @eval Main const PRINTER = $(foldl(getglobal, Symbol.(split(split(mods, ',')[end], '.')); init = Main))
Ms = Any[foldl(getglobal, Symbol.(split(mp, '.')); init = Main) for mp in split(mods, ',')]
r = try Base.invokelatest(run_tests, piece) catch e; println("TESTS RAISE ", first(sprint(showerror, e), 3000)); end
const ALLM = Method[]
Base.invokelatest(() -> Base.visit(m -> (m isa Method && any(M -> m.module === M, Ms) && push!(ALLM, m); nothing), Core.methodtable))
testy(T) = occursin(r"TOMLTests|Main\.(var|#|A|T|U|MyStruct|Foo|Bar)\b|#\d", string(T))
open(joinpath(@__DIR__, out), "w") do io
    n = 0
    for m in sort!(ALLM; by = m -> (string(m.file), m.line)), mi in Base.specializations(m)
        s = mi.specTypes
        (s isa DataType && Base.isdispatchtuple(s) && !startswith(string(m.name), "#")) || continue
        t = repr(s)
        testy(s) && continue
        ok = try Core.eval(Main, Meta.parse(t)) === s catch; false end
        ok || continue
        println(io, t); n += 1
    end
    println(n, " instances of ", length(ALLM), " methods")
end
