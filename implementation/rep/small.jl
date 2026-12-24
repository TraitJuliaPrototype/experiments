# small.jl : the least a warning costs: one method, one call left to run time
using TraitWorld; const K = Ref{Any}(1)
@warn_not_fully_typed f(n::Int) = K[] + n
t = time_ns(); f(1); println("SMALL ", round((time_ns() - t) / 1e9; digits = 2), " s")
