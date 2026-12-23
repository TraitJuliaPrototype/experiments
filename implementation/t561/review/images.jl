# (a) Random modules as images: ImT (types, sets, methods, early memberships), ImU (callers, compiled); then in a session: memberships, the same callers compiled there (valid instances that
# rest on the same edges), ImU loaded, and its code compared with code compiled then.     images.jl write <dir> <seed>;  images.jl run <seed> warm|cold
include("types.jl")
const N = 40
const SETS = ["Q", "Q", "R", "P{Int}", "P", "S1", "All{Ad,Q}", "All{Ab,Q}", "All{Q,R}", "Union{Q,Nothing}", "Union{R,A}", "Q", "Tuple{Q,Int}", "Vector{<:Q}", "Ref{Q}"]
struct Row; early; meths; ftype; srcs; late; end
function row(rng)
    dec(k) = ["@implement $s $m" for (s, m) in (member(rng) for _ in 1:k)]
    set = rand(rng, SETS); noi() = rand(rng, ["", "@noinline "]); ns() = rand(rng, ["", "@nospecialize "])
    sig() = rand(rng) < 0.3 ? rand(rng, SETS) : rand(rng) < 0.3 ? "Union{$(rtype(rng, 1)),$(rand(rng, ["A", "B", "Ga{<:R}", "Ab{<:Q}", "Vector{<:R}", "Int"]))}" : rtype(rng, 1)
    ms = [noi() * "g(x) = 0"; [noi() * "g(@nospecialize(x::$(sig()))) = $i" for i in 1:rand(rng, 1:3)]; noi() * "v(xs...) = (0, length(xs))"; [noi() * "v(x::$(sig()), ys::Vararg{$(sig())}) = ($i, length(ys))" for i in 1:2]; "w(x, y) = 0"; ["w(x::$(sig()), y::$(sig())) = $i" for i in 1:2]]
    ft = rand(rng) < 0.7 ? rand(rng, SETS) : rtype(rng, 1); t = rand(rng, SETS)
    srcs = ["g(r.x)", "v(r.x, r.x)", "w(r.x, 1)", "w(r.x, r.x)", "v(r.x)", "(r.x isa $t, g(r.x))", "(y = r.x; y isa $(rtype(rng, 1)) ? g(y) : -1)", "hasmethod(g1, Tuple{typeof(r.x)})", "v((r.x, r.x)...)", "applicable(w1, r.x, 1)", "[g(y) for y in Any[r.x]][1]", "g((r.x, 1))"]
    push!(ms, "g1(@nospecialize(x::$(sig()))) = 1", "w1(@nospecialize(x::$(sig())), y) = 1")
    return Row(dec(rand(rng, 0:3)), ms, ft, srcs, dec(rand(rng, 1:4)))
end
rows(seed) = (rng = Xoshiro(seed); [row(rng) for _ in 1:N])
tr(s) = "try; $s; catch; end"
if ARGS[1] == "write"
    dir, seed = ARGS[2], parse(Int, ARGS[3]); rs = rows(seed); pre = join([string(Base.remove_linenums!(x)) for x in PRE.args if !(x isa LineNumberNode)], "\n")
    pkg(p, body) = (mkpath(joinpath(dir, p, "src")); write(joinpath(dir, p, "src", p * ".jl"), "module $p\nusing TraitWorld\n" * body * "\nend\n"))
    q(s) = "try; Core.eval(@__MODULE__, Meta.parse($(repr(s)))); catch; end"
    pkg("ImT", join(["module M$i\n$pre\nmutable struct H; x::$(r.ftype); end\n$(join(map(q, [r.meths; r.early]), "\n"))\nend" for (i, r) in enumerate(rs)], "\n"))
    pkg("ImU", "using ImT\n" * join(["module M$i\nimport ImT.M$i: H, g, v, w, g1, w1, $(join(["Q", "R", "P", "S1", "All", "Ab", "Ac", "Ad", "Ae", "Ga", "Gb", "Gc", "Gd", "Ge", "A", "B", "C"], ", "))\n" *
        join([q("f$j(r::H) = $s") * "\n" * q("precompile(f$j, (H,))") for (j, s) in enumerate(r.srcs)], "\n") * "\nend" for (i, r) in enumerate(rs)], "\n"))
    exit()
end
using ImT
const seed = parse(Int, ARGS[2]); const rs = rows(seed); n = 0; bad = 0; kept = 0; tot = 0; naccept = 0
Ms = [getfield(ImT, Symbol(:M, i)) for i in 1:N]
ask(f, H, x) = try f(H(x)) catch e; nameof(typeof(e)) end
for (M, r) in zip(Ms, rs), d in r.late; try Core.eval(M, Meta.parse(d)) catch end; end
vals = [Any[Base.invokelatest(ev, M, v) for v in VALS] for M in Ms]
mk() = [Any[Core.eval(M, Meta.parse("(r::H) -> $s")) for s in r.srcs] for (M, r) in zip(Ms, rs)]
warm = ARGS[3] == "warm" ? mk() : nothing
isok(H, x) = try H(x); true catch; false end
Base.invokelatest() do; warm === nothing || for (M, fs, vs) in zip(Ms, warm, vals), f in fs; H = M.H; precompile(f, (H,)); for x in vs; isok(H, x) && (ask(f, H, x); break); end; end; end
Base.require(Main, :ImU)
Base.invokelatest() do
    U = Base.loaded_modules[Base.PkgId("ImU")]; fresh = mk()
    for i in 1:N, j in eachindex(rs[i].srcs)
        UM = getfield(U, Symbol(:M, i)); isdefined(UM, Symbol(:f, j)) || continue
        f = getfield(UM, Symbol(:f, j)); H = Ms[i].H
        for m in methods(f), mi in Base.specializations(m); isdefined(mi, :cache) && (global tot += 1; global kept += mi.cache.max_world == typemax(UInt)); end
        for (v, x) in zip(VALS, vals[i])
            isok(H, x) || continue
            o = ask(f, H, x); w = Base.invokelatest(ask, fresh[i][j], H, x); global n += 1
            isequal(o, w) || (global bad += 1; bad < 6 && println("seed $seed $(ARGS[3]) WRONG M$i $(rs[i].srcs[j]) at x::$(rs[i].ftype) = $v: $o, fresh $w; methods $(rs[i].meths); early $(rs[i].early); late $(rs[i].late)"))
        end
    end
end
println("seeds 1 , asked ", n, " , wrong ", bad, " , image code ", tot, " , kept ", kept, "  (seed $seed $(ARGS[3]))")
