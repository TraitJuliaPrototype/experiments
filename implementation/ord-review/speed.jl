# speed.jl: recursions over both policies against their plain twin: minimum of 30 runs, allocations, and the types.
const SRC = quote
    struct Node; v::Int; kids::Vector{Node}; end
    total(t::Node) = t.v + sum(total, t.kids; init = 0); depth(t::Node) = 1 + mapreduce(depth, max, t.kids; init = 0)
    fib(n) = n < 2 ? n : call(fib, n - 1) + call(fib, n - 2); bfib(n) = n < 2 ? n : step(bfib, n - 1) + step(bfib, n - 2)
    mk(d) = Node(d, Node[mk(d - 1) for _ in 1:(d > 0 ? 4 : 0)])
end
@eval module Q; call(f, n) = f(n); step(f, n) = ($(Expr(:meta, :facts_boundary)); f(n)); end
@eval module P; import ..Q: call, step; $(SRC.args...); end
const HAS = isdefined(Core, :implements); if HAS; @eval module F; Base.Experimental.@compiler_options facts = true; import ..Q: call, step; $(SRC.args...); end; end
function t_(f, x); f(x); m = typemax(UInt); a = 0; for _ in 1:30; s = time_ns(); a = @allocated f(x); m = min(m, time_ns() - s); end; "$(round(m / 1e6, digits = 3)) ms $(a) B $(only(Base.return_types(f, (typeof(x),))))"; end
for M in (HAS ? (P, F) : (P,)); t = M.mk(6); println(nameof(M), ": total ", t_(M.total, t), "; depth ", t_(M.depth, t), "; fib ", t_(M.fib, 24), "; through a boundary ", t_(M.bfib, 24)); end
