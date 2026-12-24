module OrF # by facts: its recursions go through OrP's plain functions, its boundary and Base's `sum`
Base.Experimental.@compiler_options facts = true
import OrP
fl(x) = 10
r(x, n) = n <= 0 ? OrP.leaf(x) : OrP.call(r, x, n - 1) + OrP.bnd(r2, x, n - 1)
r2(x, n) = n <= 0 ? fl(x) : OrP.inl(r, x, n - 1)
s(x, n) = n <= 0 ? OrP.leaf(x) : sum(i -> s(x, n - 1), (1, 2)) + fl(x)
precompile(r, (Int, Int)); precompile(s, (Int, Int))
end
