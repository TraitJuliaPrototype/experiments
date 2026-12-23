# two candidates for a real error of Statistics, in the package as shipped
using Statistics
t(f) = try f() catch e; first(sprint(showerror, e), 160) end
println("varm(1:3, [2.0]) = ", t(() -> varm(1:3, [2.0])))
println("varm([1,2,3], [2.0]) = ", t(() -> varm([1, 2, 3], [2.0])))
A = [1.0 2.0; 3.0 4.0]; v = vec(A)
println("quantile!(vector, [0.3]; alpha = 1, beta = 0) = ", quantile!(copy(v), [0.3]; alpha = 1.0, beta = 0.0))
println("quantile!(matrix, [0.3]; alpha = 1, beta = 0) = ", quantile!(copy(A), [0.3]; alpha = 1.0, beta = 0.0))
println("quantile!(q, matrix, [0.3]; alpha = 1, beta = 0) = ", quantile!([0.0], copy(A), [0.3]; alpha = 1.0, beta = 0.0))
