using TraitWorld
@trait Q
struct Foo{T<:Q} end
struct HT; x::Int; end
f(x) = Foo{typeof(x)}; f2(x) = Foo{typeof(x)}; f3(x) = Foo{typeof(x)}
w0 = Base.get_world_counter(); @implement Q HT
w1 = Base.get_world_counter()
r(w, f) = try repr(Base.invoke_in_world(w, f, HT(1))) catch e; string(nameof(typeof(e))) end
println("w0 ", w0, " w1 ", w1, " f ", r(w0, f), " ", r(w1, f))
delete_membership(Q, HT)
w2 = Base.get_world_counter()
println("ended: f2 w0 ", r(w0, f2), " w1 ", r(w1, f2), " w2 ", r(w2, f2))
@implement Q HT
w3 = Base.get_world_counter()
println("again: f3 w0 ", r(w0, f3), " w1 ", r(w1, f3), " w2 ", r(w2, f3), " w3 ", r(w3, f3))
println(ccall(:jl_applies_open_bounds, Cint, (Any,), Foo))
for (w, n) in ((w0, 0), (w1, 1), (w2, 2), (w3, 3))
  println(n, " ", w, " return_types ", Base.return_types(f3, (HT,); world = w), " code_typed ", code_typed(f3, (HT,); world = w)[1][1].code[end])
end
