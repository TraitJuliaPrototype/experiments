# The place gate n241's list allows in `verify_call` (the review of t561, §2): when an image loads, its call with two matches is checked against the methods
# added since by `typeintersect`. In which world does it ask? `J` adds a method at a set, and a type that is in both sets.   vcall.jl write <dir>; vcall.jl J U
if ARGS[1] == "write"
    pkg(p, body) = (mkpath(joinpath(ARGS[2], p, "src")); write(joinpath(ARGS[2], p, "src", p * ".jl"), "module $p\nusing TraitWorld\n" * body * "\nend\n"))
    pkg("VcT", "@trait P; @trait R; @trait S; struct M end; struct N end; @implement P M; struct H; x::P; end; for g in (:g1, :g2, :g3); @eval (@noinline \$g(x) = 0; @noinline \$g(x::M) = 3); end; @noinline g4(x, y) = 0; @noinline g4(x::M, y) = 3; struct K{T} end")
    pkg("VcU", "using VcT: H, g1, g2, g3, g4; f1(h::H) = g1(h.x); f2(h::H) = g2(h.x); f3(h::H) = g3(h.x); f4(h::H) = g4(h.x, 1); for f in (f1, f2, f3, f4); precompile(f, (H,)); end")
    pkg("VcJ", "import VcT; using VcT: N, P, R, K; @implement P N; @implement R N; @implement P K{Int}; @implement R K{Int}; VcT.g1(x::R) = 1; VcT.g2(x::Core.All{P,R}) = 1; VcT.g3(x::N) = 1; VcT.g4(x::R, y) = 1")
    exit()
end
using TraitWorld, VcT
for s in ARGS; Base.require(Main, Symbol("Vc", s)); end
Base.invokelatest() do
    U = Base.loaded_modules[Base.PkgId("VcU")]; h = VcT.H(VcT.N()); w = 0
    for f in (:f1, :f2, :f3, :f4)
        F = getfield(U, f); ci = [mi.cache for m in methods(F) for mi in Base.specializations(m) if isdefined(mi, :cache)]; kept = any(c -> c.max_world == typemax(UInt), ci); r = F(h); w += r != 1
        println("  ", f, "  kept ", kept, "  answer ", r, r == 1 ? "" : "  WRONG")
    end
    println(join(ARGS, " "), ": wrong ", w, " of 4")
end
