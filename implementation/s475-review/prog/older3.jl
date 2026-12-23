# which method at the member and which membership leaves the warm caller stale (seed 5791); each in a function of its own
using TraitWorld
at(f, x...) = try Base.invokelatest(f, x...) catch e; nameof(typeof(e)) end
ev(e) = Core.eval(Main, e)
defs = ["(x::J)" => "one", "(x::J, xs...)" => "vararg", "(x::J, xs::Int...)" => "vararg Int", "(x::J, xs::T...) where {T}" => "vararg T", "(x::J, xs::Vararg{T,N}) where {T,N}" => "vararg T,N",
    "(x::J, xs::Vararg{Any,N}) where {N}" => "vararg N", "(x::J, xs::T...) where {T<:Number}" => "vararg T<:Number", "(x::S, xs::T...) where {T,S<:J}" => "S<:J, vararg T", "(x::JP{T}, xs::T...) where {T}" => "JP{T}, vararg T"]
n = 0
for how in ("type joins", "trait joins"), (d, name) in defs
    global n += 1; Q, Z, J, K, f, w, c, JP = Symbol.(("Q", "Z", "J", "K", "f", "w", "c", "JP"), n)
    ev(:(@trait $Q)); ev(:(@trait $Z)); ev(:(struct $J end)); ev(:(struct $JP{T} end)); ev(:(struct $K end)); ev(:(@implement $Q $K)); ev(:(@implement $Z $J)); ev(:(@implement $Z $JP{Int}))
    ev(Meta.parse("$f(::$Q) = 1")); ev(Meta.parse(f |> string |> (s -> s * replace(d, r"JP|J" => x -> x == "JP" ? "$JP" : "$J") * " = 2")))
    ev(:($w(r::Ref{$Q}) = $f(r[]))); ev(:($c(r::Ref{$Q}) = $f(r[]))); mk(x) = ev(:(Ref{$Q}($x()))); k = mk(K); at(ev(w), k)
    M = occursin("JP", d) ? :($JP{Int}) : J
    how == "type joins" ? ev(:(@implement $Q $M)) : ev(:(@implement $Q $Z))
    r = mk(M); a = (at(ev(f), r[]), at(ev(w), r), at(ev(c), r)); println(rpad(how, 14), rpad(name, 18), a, allequal(a) ? "" : "   STALE")
end
# the query's own `Vararg`, and two that share no type but can both be empty
@trait QV; @trait ZV; struct KV end; @implement QV KV; struct J1 end; struct J2 end; struct J3 end; struct J4 end
o1(xs::QV...) = 1; o1(x::J1) = 2; o2(x::QV, ys::Int...) = 1; o2(x::J2, ys::String...) = 2; o3(xs::QV...) = 1; o3(x::J3, y::J3, zs...) = 2; o4(x::QV, y) = 1; o4(xs::J4...) = 2
w1(v::Vector{QV}) = o1(v...); w2(r::Ref{QV}, ys::Vector{Int}) = o2(r[], ys...); w3(v::Vector{QV}) = o3(v...); w4(r::Ref{QV}, s::Ref{Any}) = o4(r[], s[])
c1(v::Vector{QV}) = o1(v...); c2(r::Ref{QV}, ys::Vector{Int}) = o2(r[], ys...); c3(v::Vector{QV}) = o3(v...); c4(r::Ref{QV}, s::Ref{Any}) = o4(r[], s[])
k = Ref{QV}(KV()); w1(QV[KV()]); w2(k, Int[]); w3(QV[KV(), KV()]); w4(k, Ref{Any}(1))
for J in (J1, J2, J3, J4); ev(:(@implement QV $J)); end
r(J) = ev(:(Ref{QV}($J()))); vv(J, n) = ev(:(QV[$J() for _ in 1:$n]))
for (n, w, c, a) in (("o1", w1, c1, (vv(J1, 1),)), ("o2", w2, c2, (r(J2), Int[])), ("o3", w3, c3, (vv(J3, 2),)), ("o4", w4, c4, (r(J4), Ref{Any}(J4()))))
    println(n, "  ", (at(w, a...), at(c, a...)), at(w, a...) === at(c, a...) ? "" : "   STALE")
end
