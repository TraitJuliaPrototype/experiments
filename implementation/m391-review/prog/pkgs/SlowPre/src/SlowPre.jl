# a package that takes about 10 s to precompile, in inference and compile
module SlowPre
@noinline hh(::Val{n}, x) where {n} = (s = x; for i in 1:3; s = muladd(s, i, n); end; s % 7)
for j in 1:8
    f = Symbol(:heavy, j)
    @eval @generated $f(x) = Expr(:block, :(s = $$j), [:(s += hh(Val($(i + 10000 * $j)), x)) for i in 1:1500]..., :(return s))
    @eval precompile($f, (Int,))
end
end
