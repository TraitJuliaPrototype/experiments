# dispatch.jl: what a call that is dispatched when it runs costs, by the shape of the callee, and small loops that read a tuple of an element of unknown type
const N=200_000
const anys = Any[isodd(i) ? i : Float64(i) for i in 1:N]
const tups = Any[(isodd(i) ? i : Float64(i), i) for i in 1:N]
id1(x) = x
idt(t::Tuple) = t
idn(@nospecialize(t::Tuple), i::Int) = t
ids(t::Tuple, i::Int) = i
const RI = Ref{Any}(1)
l1(a, f) = (for x in a; f(x); end)
l2(a, f) = (i = RI[]; for x in a; f(x, i); end)
gi(t, i) = getindex(t, i)
r(n, f, a...) = (f(a...); f(a...); println(rpad(n, 60), lpad(round(minimum(@elapsed(f(a...)) for _ in 1:9)*1e9/N, digits=1), 8), " ns"))
r("a function of one argument, at Int or Float64", l1, anys, id1)
r("a function of one argument, at the two tuple types", l1, tups, idt)
r("two arguments, specialized", l2, tups, ids)
r("two arguments, @nospecialize tuple", l2, tups, idn)
r("getindex(t::Tuple, i)", l2, tups, getindex)
r("Base.indexed_iterate(t::Tuple, i)", l2, tups, Base.indexed_iterate)
gen(a) = (s = 0; y = iterate(a); while y !== nothing; s += 1; y = iterate(a, y[2]::Int); end; s)
f(x) = x + 1
r("iterate a Vector{Any} by hand, y[2]::Int", gen, anys)
r("collect(f(x) for x in anys)", a -> collect(f(x) for x in a), anys)
r("sum(f, anys)", a -> sum(f, a), anys)
r("foldl(+, anys)", a -> foldl(+, a), anys)
r("for (i, x) in enumerate(anys)", a -> (n = 0; for (i, x) in enumerate(a); n += i; end; n), anys)
r("for (x, y) in zip(anys, anys)", a -> (n = 0; for (x, y) in zip(a, a); n += 1; end; n), anys)
