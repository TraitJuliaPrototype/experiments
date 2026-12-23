# (a, finding 621) Where a lookup's drop names no one pair, the edge is at every membership of the set (gf.c drop_cells: `Any`; compiler §4.8). It is no absence: a valid instance can
# rest on it while memberships are in force. `jl_absence_held_since` takes that instance as the proof that nothing joined since an image's code was made.
#     held.jl write <dir>;  held.jl <steps>: J (image: the membership), late (the membership in the session), warm (code of the session that rests on the edge), V (an image that does), U (the caller's image)
const ROWS = [("a method at a family of R", "g(x) = 0; g(x::W{<:R}) = 1", "g(h.x)"), ("not inlined", "@noinline g(x) = 0; @noinline g(x::W{<:R}) = 1", "g(h.x)"), ("a union with one", "g(x) = 0; g(x::Union{W{Rm},Vector{<:R}}) = 1", "g(h.x)"),
              ("two match", "@noinline g(x) = 0; @noinline g(x::M) = 3; @noinline g(x::W{<:R}) = 1", "g(h.x)"), ("two match, inlined", "g(x) = 0; g(x::M) = 3; g(x::W{<:R}) = 1", "g(h.x)"), ("two match, two sets", "@noinline g(x) = 0; @noinline g(x::Core.All{P,R}) = 3; @noinline g(x::W{<:R}) = 1", "g(h.x)"),
              ("two arguments, two match", "@noinline g(x, y) = 0; @noinline g(x::M, y) = 3; @noinline g(x::W{<:R}, y) = 1", "g(h.x, 2)"), ("two match, one pair", "@noinline g(x) = 0; @noinline g(x::M) = 3; @noinline g(x::W{Rm}) = 1", "g(h.x)"),
              ("two arguments", "g(x, y) = 0; g(x::W{<:R}, y) = 1", "g(h.x, 2)"), ("a vararg", "g(x...) = 0; g(x::W{<:R}, y::Int...) = 1", "g(h.x)"), ("a control: one pair", "g(x) = 0; g(x::W{Rm}) = 1", "g(h.x)"),
              # (t561) a pair named, and a membership of it in force: a lookup at `All{P,R}` drops the method at `N`, which is in `P` and not in `R`
              ("a named pair: isa", "", "h.n isa P ? 1 : 0"), ("a named pair: dispatch", "@noinline g(x::P) = 1; @noinline g(x) = 0", "g(h.n)"), ("a named pair: a branch", "", "(n = h.n; n isa P ? length(\"a\") : 0)")]
if ARGS[1] == "write"
    pkg(p, body) = (mkpath(joinpath(ARGS[2], p, "src")); write(joinpath(ARGS[2], p, "src", p * ".jl"), "module $p\nusing TraitWorld\n" * body * "\nend\n"))
    each(f) = join((f(i) for i in eachindex(ROWS)), "\n")
    pkg("HeldT", each(i -> "module R$i; using TraitWorld; @trait P; @trait R; struct M end; struct Rm end; struct W{T} end; struct W2{T} end; @implement P M; @implement R Rm; struct N end; struct MB end; @implement P MB; @implement R MB; struct H; x::P; n::N; y::Core.All{P,R}; end; H(x) = H(x, N(), MB()); k2(x) = 0; k2(x::N) = 1; k(x) = 0; k(x::W2{<:R}) = 1; $(ROWS[i][2]); end"))
    pkg("HeldU", "using HeldT\n" * each(i -> "module R$i; import HeldT.R$i: H, P; import HeldT.R$i as TM; $(occursin("g(", ROWS[i][3]) ? "import HeldT.R$i: g" : ""); f(h::H) = $(ROWS[i][3]); precompile(f, (H,)); end"))
    pkg("HeldJ", "using HeldT\n" * each(i -> "module R$i; using TraitWorld; import HeldT.R$i: P, W, N; @implement P W{T} where {T}; @implement P N; end"))
    pkg("HeldV", "using HeldT, HeldJ\n" * each(i -> "module R$i; import HeldT.R$i: H, k, k2; f(h::H) = k(h.x) + k2(h.y); precompile(f, (H,)); end"))
    exit()
end
using TraitWorld, HeldT
isabs(s) = (u = Base.unwrap_unionall(s); u isa DataType && length(u.parameters) == 3 && u.parameters[1] === typeof(Core.implements))
code(f) = [mi.cache for m in methods(f) for mi in Base.specializations(m) if isdefined(mi, :cache)]
relies(f) = any(ci -> ci.max_world == typemax(UInt) && any(i -> ci.edges[i-1] === 0 && isabs(ci.edges[i]), 2:length(ci.edges)), code(f)); isvalid_(f) = any(ci -> ci.max_world == typemax(UInt), code(f))
Ts = [getfield(HeldT, Symbol(:R, i)) for i in eachindex(ROWS)]; use(f, T) = Base.invokelatest(f, Base.invokelatest(T.H, T.M()))
for s in ARGS
    s in ("J", "U", "V") ? Base.require(Main, Symbol("Held", s)) : s == "late" ? foreach(T -> Core.eval(T, :(begin; @implement P W{T} where {T}; @implement P N; end)), Ts) : foreach(T -> use(Core.eval(T, :(warm(h::H) = k(h.x) + k2(h.y))), T), Ts)
    s == "V" && foreach(i -> use(getfield(Base.loaded_modules[Base.PkgId("HeldV")], Symbol(:R, i)).f, Ts[i]), eachindex(Ts))
end
Base.invokelatest() do
    U = Base.loaded_modules[Base.PkgId("HeldU")]; wrong = 0; println(join(ARGS, " "), "warm" in ARGS ? ": the session's code rests on the edge and is valid in $(count(T -> relies(T.warm), Ts)) of $(length(Ts))" : ":")
    for (i, T) in enumerate(Ts)
        f = getfield(U, Symbol(:R, i)).f; v = isvalid_(f); h = T.H(T.W{T.Rm}()); r = f(h); fresh = Base.invokelatest(Core.eval(T, Meta.parse("h -> $(ROWS[i][3])")), h); wrong += r != 1
        println("  ", rpad(ROWS[i][1], 28), "the image's code kept ", rpad(v, 6), " answer ", r, "  fresh ", fresh, r == 1 ? "" : "  WRONG")
    end
    println("  wrong ", wrong, " of ", length(ROWS))
end
