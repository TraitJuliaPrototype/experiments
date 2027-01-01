# two models, one without parameters: the problems differ in the parameter type P, so their vector is a join (join.jl). Does a build take it?
using TraitWorld, TraitDifferentialEquations
decay!(du, u, p, t) = (@. du = -p * u; nothing)
sat!(du, u, p, t) = (@. du = -u / (1 + u / 20); nothing)
probs() = [ODEProblem(decay!, [1.0, 2.0], (0.0, 24.0), [0.1, 0.2]), ODEProblem(sat!, [1.0, 2.0], (0.0, 24.0))]
ends() = [solve(p, Tsit5(); saveat = 24.0).u[end] for p in probs()]
main(args::Vector{String}) = (for u in ends() println(u[1]) end; 0)
println("eltype ", eltype(probs()) === Any ? "Any" : "not Any", "; solved: ", ends())
println("inferred of ends: ", Base.infer_return_type(ends, Tuple{}))
r = fully_typed(main, (Vector{String},)); show(stdout, MIME"text/plain"(), r); println()
