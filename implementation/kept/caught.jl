# caught.jl: a program that catches an exception whose fields inference knows
using TraitWorld
known(xs, i) = xs[i]
main(args::Vector{String}) = try known([1, 2], length(args)) catch e; e isa BoundsError ? 0 : rethrow() end
println(try isfullytyped(fully_typed(main, (Vector{String},))) catch e; first(sprint(showerror, e), 160) end)
