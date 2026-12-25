# results.jl <1-4> check|session: a recursion whose result's type grows, the smallest programs of the sweep's kind that does not end (finding 958). By ../kept-review/run.sh, ARM=stage|base
using TraitWorld
nest(n::Int) = n == 0 ? 1.0 : (nest(n - 1),)
pair(n::Int) = n == 0 ? 1.0 : (pair(n - 1), 1)
mapped(t, n::Int) = n == 0 ? 1.0 : map(x -> mapped(x, n - 1), (1, t))
two(n::Int) = n == 0 ? 1.0 : (two(n - 1), two(n - 1))
main1(args::Vector{String}) = (nest(length(args)); 0)
main2(args::Vector{String}) = (pair(length(args)); 0)
main3(args::Vector{String}) = (mapped(1, length(args)); 0)
main4(args::Vector{String}) = (two(length(args)); 0)
const f = getglobal(Main, Symbol(:main, ARGS[1])); const t = time()
r = ARGS[2] == "check" ? isfullytyped(fully_typed(f, (Vector{String},))) : code_typed(f, (Vector{String},))[1][2]
println(f, ", ", ARGS[2], ": ", r, " in ", round(time() - t; digits = 1), " s")
