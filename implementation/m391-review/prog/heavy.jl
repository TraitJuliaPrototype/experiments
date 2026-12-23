# one long inference and compile, no trait
@noinline hh(::Val{n}, x) where {n} = (s = x; for i in 1:3; s = muladd(s, i, n); end; s % 7)
@generated heavy(x) = Expr(:block, :(s = 0), [:(s += hh(Val($i), x)) for i in 1:parse(Int, get(ENV, "HN", "4000"))]..., :(return s))
