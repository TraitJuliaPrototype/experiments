# t527 (E-913): the callers of pkgs/callers.jl in package images, `@implement Q B` in the session (`decl`), or in another package, in every
# order. After each step every caller loaded is asked, and a new copy.      images.jl <step>...
using TraitWorld, NTypes
joined = false; users = Module[]; bad = n = 0
want(j) = j ? "2.5 2.5 2.5 2.5 2.5 2.5 2.5 1 2.5" : "raises raises raises raises raises -1 raises 1 -2"
for s in ARGS
    s == "decl" ? (@eval @implement Q B) : (m = Base.require(Main, Symbol(s)); isdefined(m, :CALLS) && push!(users, m))
    s in ("decl", "NJoin", "NUseJoined") && (global joined = true)
    New = Core.eval(Main, :(module $(gensym(:New)); using TraitWorld, NTypes; include($(joinpath(@__DIR__, "pkgs", "callers.jl"))); end))
    for M in [users; New]
        got = Base.invokelatest(Base.invokelatest(getglobal, M, :answers)); global n += 1
        got == want(joined) || (global bad += 1; println("  ", join(ARGS, " "), ": ", M === New ? "new" : M, " after $s: ", got, ", wanted ", want(joined)))
    end
end
println(rpad(join(ARGS, " "), 40), " asked ", n, ", wrong ", bad, bad == 0 ? "  right" : "  WRONG")
