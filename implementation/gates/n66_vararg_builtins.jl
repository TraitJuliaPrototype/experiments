# Gate (W-187's finding; compiler §4.8): the design's readers of a builtin call's argument types take an argument
# list that ends in a `Vararg`, as a call through `_apply` gives (`setfield!(args...)`, `memoryrefset!(args...)`,
# `getproperty(args...)`, `typeassert(args...)`): inference finishes, and the calls run. Revise's `watch_manifest`
# met the first.
include("util.jl")
mutable struct MB; x::Int; end
st(args...) = setfield!(args...)
ms(args...) = Core.memoryrefset!(args...)
gp(args...) = getproperty(args...)
ta(args...) = typeassert(args...)
for (f, T) in ((st, Tuple{MB, Vararg{Any}}), (ms, Tuple{Vararg{Any}}), (gp, Tuple{Vararg{Any}}), (ta, Tuple{Any, Vararg{Any}}))
    Base.code_typed(f, T)                                        # no internal error
end
b = MB(1)
@assert st(b, :x, 2) == 2 && b.x == 2
m = Memory{Int}(undef, 1); r = Core.memoryrefnew(m)
ms(r, 5, :not_atomic, true); @assert m[1] == 5
@assert gp(b, :x) == 2 && ta(3, Int) == 3
v = Any[b, :x, 7]; @assert st(v...) == 7
println("n66_vararg_builtins: OK")
