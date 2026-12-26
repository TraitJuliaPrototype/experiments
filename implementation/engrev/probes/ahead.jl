# what `builds_ahead` says of the packages of cases/ that pass and do not build or raise
include("lib.jl")
body(c, p) = (t = read(joinpath(@__DIR__, "../cases/$c/$p.jl"), String); N = uppercasefirst(c); for q in "ABC"; t = replace(t, Regex("\\b$q\\b") => "$N$q"); end; replace(replace(t, Regex("using TraitWorld, $(N)A, $(N)B") => "using TraitWorld, Main.$(N)A, Main.$(N)B"), Regex("using TraitWorld, $(N)A\\b(?!,)") => "using TraitWorld, Main.$(N)A"))
for c in ("config", "wide", "cond2", "cond", "cell3"), p in "ABC"
    isfile(joinpath(@__DIR__, "../cases/$c/$p.jl")) || continue
    N = Symbol(uppercasefirst(c), p)
    r = try quiet(() -> Base.invokelatest(include_string, Main, body(c, p))); "PASSES" catch e; "REFUSED " * first(clean(sprint(showerror, unwrap_(e))), 300) end
    println("== $N: $r"); r == "PASSES" || continue
    println(clean(Base.invokelatest(sprint, show, MIME"text/plain"(), Base.invokelatest(builds_ahead, Base.invokelatest(getglobal, Main, N)))))
end
