# would "refuse where `builds_ahead` says fails" refuse good packages? The three repaired user packages, and a typed caller of each
include("lib.jl")
CALL = Dict("heap" => "function go(n::Int)::Int\n    return sum(topk([3, 1, n], 2))\nend", "parser" => "function go(n::Int)::Float64\n    return evaluate(\"1 + 2*(x - 3)^2\", Dict{String,Float64}(\"x\" => 5.0))\nend", "fixed" => "function go(n::Int)::Float64\n    return mean_([1.0, 2.0]) + dot_([1.0, 2.0], [3.0, 4.0])\nend")
for n in ("heap", "parser", "fixed")
    N = "M" * n
    mod(N, read(joinpath(@__DIR__, "../user/$(n)2.jl"), String); n = 1500) || continue
    mod("C$n", "using ..$N\nexport go\n$(CALL[n])"; n = 1500)
    for m in (N, "C$n")
        isdefined(Main, Symbol(m)) || continue
        t = @elapsed s = clean(Base.invokelatest(sprint, show, MIME"text/plain"(), Base.invokelatest(TW.builds_ahead, Base.invokelatest(getglobal, Main, Symbol(m)))))
        println("== builds_ahead($m), ", round(t; digits = 1), " s\n", first(s, 1800))
    end
    isdefined(Main, Symbol("C$n")) && run("C$n.go(2)")
end
