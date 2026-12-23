# E-891: what the order costs where it is asked: `cost.jl <part> <N>`, run under `perf stat` (user instructions), N = 0 the
# process alone. `insert`: N methods of one function, each at a set of its own, a union and a closed type (every insertion
# meets every earlier method at a set); `plain`: N plain methods of one function; `match`: 60 methods at sets and one at `Any`,
# then N queries for every method that a wide signature meets, sorted.
using TraitWorld
const P, N = ARGS[1], parse(Int, ARGS[2])
@trait Top
for i in 1:60; @eval (@trait $(Symbol(:Q, i))); i % 3 == 0 && @eval (@implement Top $(Symbol(:Q, i))); end
if P == "insert"
    for i in 1:N; q = Symbol(:Q, mod1(i, 60)); Core.eval(Main, i % 3 == 0 ? :(m(::$q, ::Val{$i}) = $i) : i % 3 == 1 ? :(m(::Union{$q,Int}, ::Val{$i}) = $i) : :(m(::Integer, ::Val{$i}) = $i)); end
    N > 0 && Base.invokelatest(getglobal(Main, :m), 1, Val(2))
elseif P == "plain"
    for i in 1:N; Core.eval(Main, :(m(::Val{$i}, ::Vector{T}, ::T) where {T} = $i)); end
elseif P == "match"
    for i in 1:60; q = Symbol(:Q, i); Core.eval(Main, i % 2 == 0 ? :(m(x::$q) = $i) : :(m(x::Union{$q,Int}) = $i)); end; Core.eval(Main, :(m(x) = 0))
    f = Base.invokelatest(getglobal, Main, :m); for _ in 1:N; Base.invokelatest(Base._methods_by_ftype, Tuple{typeof(f),Any}, -1, Base.get_world_counter()); end
end
