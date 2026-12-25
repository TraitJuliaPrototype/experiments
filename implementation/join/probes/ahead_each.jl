# ../../comp/ahead.jl's `builds_ahead`, each question with its time as it is asked (to stderr)
using TraitWorld, Lab
const B = TraitWorld.Bounds; const T0 = time()
Core.eval(B, :(function ask_build_timed(@nospecialize(sig), world::UInt, base)
    t = time(); s = first(replace(string(sig), r"\s+" => " "), 260); println(stderr, "ASK ", ASKED[], " ", s); r = ask_build(sig, world, base); d = time() - t
    d > 1 && println(stderr, "TOOK ", round(d, digits = 1), " s  ", s); return r
end))
src = read(joinpath(pkgdir(TraitWorld), "src", "bounds_builds.jl"), String); i = findfirst("function answer!(", src); j = findnext("::Answer\nend", src, last(i))
Core.eval(B, Meta.parse(replace(src[first(i):last(j)], "ask_build(c, world, base)" => "ask_build_timed(c, world, base)")))
const PARTS = get(ENV, "PARTS", "packages programs")
occursin("packages", PARTS) && for p in (:Uncertain, :RingBuffers, :SortedMaps, :Numerics, :TextTables, :Lab)
    M = Base.require(Main, p); t = time(); r = Base.invokelatest(builds_ahead, M)
    println(stderr, "AHEAD ", p, " ", round(time() - t, digits = 1), " s")
end
occursin("programs", PARTS) && for f in ("prog", "closed")
    m = Module(Symbol(f)); Base.include(m, joinpath(@__DIR__, "..", "..", "comp", "plain", f * ".jl")); t = time()
    r = Base.invokelatest(program_report, Base.invokelatest(getglobal, m, :main), (Vector{String},)); println(stderr, "PROGRAM ", f, " ", round(time() - t, digits = 1), " s")
end
