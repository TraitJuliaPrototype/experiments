# m424-review (E-824): ns for one application made at run time, the least of 25 rounds of 20000.      costab.jl
struct Pl{T<:Real} end
app(@nospecialize(H), @nospecialize(T), n) = (for _ in 1:n; Base.inferencebarrier(H){Base.inferencebarrier(T)}; end)
app2(@nospecialize(H), @nospecialize(T), n) = (for _ in 1:n; Base.inferencebarrier(H){Base.inferencebarrier(T),Base.inferencebarrier(T)}; end)
least(f, a...) = (f(a..., 10); minimum(_ -> (t = time_ns(); f(a..., 20000); (time_ns() - t) / 20000), 1:25))
r(x) = rpad(round(x; digits = 1), 6)
println("Vector ", r(least(app, Vector, Int)), " Set ", r(least(app, Set, Int)), " Ref ", r(least(app, Ref, String)), " Pl ", r(least(app, Pl, Int)), " Dict ", r(least(app2, Dict, Int)), " Pair ", r(least(app2, Pair, Int)))
