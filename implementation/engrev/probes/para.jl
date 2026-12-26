include("lib.jl")
b(p) = replace(read(joinpath(@__DIR__, "../cases/para/$p.jl"), String), "using TraitWorld, A, B" => "using TraitWorld, Main.A, Main.B")
for p in "ABC"; r = try quiet(() -> Base.invokelatest(include_string, Main, b(p))); "PASSES" catch e; clean(sprint(showerror, unwrap_(e))) end; println(p, ": ", first(r, 500)); end
Core.eval(Main, :(using Main.A, Main.B))
typed("A.score(Tagged(1, 2.5), t -> t.a, [Tagged(1, 0.5)])"); typed("A.score(1, t -> t, [1])"); typed("A.score(1//2, t -> 1, [1//2])")
