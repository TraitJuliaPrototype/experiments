using TraitWorld
@trait PP; @trait QQ; @trait RR; @implement PP RR
struct A1 end; @implement PP A1
struct A2 end; @implement QQ A2
@trait Z; struct M end; @implement Z M
for (n, d) in (("f", "@nospecialize(x::T)"), ("g", "x::T"), ("h", "x::Union{QQ,A1}"))
    w = startswith(d, "x::U") ? "" : " where {T<:Union{QQ,A1}}"
    Core.eval(Main, Meta.parse("$n(x::Z) = 1")); Core.eval(Main, Meta.parse("$n($d)$w = 2"))
    Core.eval(Main, Meta.parse("w$n(r) = $n(r[])"))
end
W = Base.RefValue{Union{A1,QQ}}
call(f, x) = Base.invokelatest(f, x)
println("before: ", [call(w, W(A2())) for w in (wf, wg, wh)])
@implement QQ Z
println("after the join, callers from before: ", [call(w, W(M())) for w in (wf, wg, wh)])
v1(r) = f(r[]); v2(r) = g(r[]); v3(r) = h(r[])
println("callers made after: ", [call(w, W(M())) for w in (v1, v2, v3)], " dynamic ", [call(w, M()) for w in (f, g, h)])
T = Tuple{typeof(f),Union{A1,QQ}}
println(call(q -> Base._methods_by_ftype(q, -1, Base.get_world_counter()), T))
println(call(q -> Base.morespecific(methods(f)[1].sig, methods(f)[2].sig), 1), " ", methods(f))
