# growconst.jl: a recursion by facts whose argument grows, called with a constant depth, from a plain caller and from a caller by facts.
module F; isdefined(Core, :implements) && Core.eval(F, :(Base.Experimental.@compiler_options facts = true))
wt(x::Int) = x; wt(x::Float64) = 1; wt(x::Tuple) = 1 + wt(x[1])
g(x, n) = n <= 0 ? wt(x) : wt(g((1, x), n - 1)) + 1
typed(x) = g(x, 1); typed2(x) = g(x, 2)
pw(x, ::Val{0}) = 1; pw(x, ::Val{N}) where {N} = x * pw(x, Val(N - 1))                    # the depth in the type
nest(x, n) = n == 0 ? x : nest((x,), n - 1); usenest(x) = nest(x, 2)                          # the result's type from the constant
end
plain(x) = F.g(x, 1); plain2(x) = F.g(x, 2); pn(x) = F.nest(x, 2); pn1(x) = F.nest(x, 1); pp(x) = F.pw(x, Val(4))
for (n, f) in (("plain caller, depth 1", plain), ("plain caller, depth 2", plain2), ("facts caller, depth 1", F.typed), ("facts caller, depth 2", F.typed2), ("plain nest 1", pn1), ("plain nest 2", pn), ("facts nest 2", F.usenest), ("plain pw", pp))
    precompile(f, (Float64,)); mi = Base.method_instance(f, (Float64,)); println("  ", rpad(n, 24), mi.cache.rettype); end
