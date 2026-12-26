# pointer.jl: the first pointer of a split's table in a session (`Base._split_pointer`), and a second: ms each. Run with --trace-compile=stderr --trace-compile-timing.
struct P1; x::Int; end; struct P2; x::Int; end; op(p, x::Float64) = p.x + x
for T in (P1, P2)
    t = @elapsed Base._split_pointer(typeof(op), T, Float64, Tuple{Float64})
    println(T, " ", round(1000t, digits = 1), " ms")
end
