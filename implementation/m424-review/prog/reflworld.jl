# m424-review (E-816, finding 466): `Base.return_types(f, t; world = w)` before `f` is compiled: in which world does inference
# ask, and what does the code it leaves in the cache answer? Beside an `isa`, a `<:` and an application.   reflworld.jl
using TraitWorld
@trait Q
struct Foo{T<:Q} end
struct HT; x::Int; end
for k in 1:4; @eval ($(Symbol(:a, k))(x) = Foo{typeof(x)}; $(Symbol(:i, k))(x) = x isa Q; $(Symbol(:s, k))(x) = typeof(x) <: Q); end
w0 = Base.get_world_counter()
@implement Q HT
w1 = Base.get_world_counter()
delete_membership(Q, HT)
w2 = Base.get_world_counter()
r(w, f) = try repr(Base.invoke_in_world(w, f, HT(1))) catch e; string(nameof(typeof(e))) end
for (n, w) in (("w0, before", w0), ("w1, while a member", w1)), (fs, what) in ((i1, "isa"), (s1, "<:"), (a1, "application"))
    f = getglobal(Main, Symbol(first(string(nameof(fs))), n[2] == '0' ? 1 : 2))
    q = Base.return_types(f, (HT,); world = w)
    println(rpad("return_types first, $n", 40), rpad(what, 12), "  returned ", q, "  then runs: ", r(w, f), "; never reflected: ", r(w, getglobal(Main, Symbol(first(string(nameof(fs))), n[2] == '0' ? 3 : 4))))
end
