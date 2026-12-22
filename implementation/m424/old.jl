# m424 (E-790): code compiled for an older world after the set changed has that world's answer.   old.jl
using TraitWorld
@trait Q
struct HT; x::Int end
struct Foo{T<:Q} end
f(x) = Foo{typeof(x)}; g(x) = (try Foo{typeof(x)} catch e; :raises end)
r(w, f) = try repr(Base.invoke_in_world(w, f, HT(1))) catch e; string(nameof(typeof(e))) end
w0 = Base.get_world_counter()
@implement Q HT
w1 = Base.get_world_counter()
println("compiled after: old ", r(w0, f), " ", r(w0, g), "; new ", r(w1, f), " ", r(w1, g))
f2(x) = Foo{typeof(x)}; g2(x) = (try Foo{typeof(x)} catch e; :raises end)
w1 = Base.get_world_counter()
delete_membership(Q, HT)
w2 = Base.get_world_counter()
println("ended, compiled after: old ", r(w1, f2), " ", r(w1, g2), "; new ", r(w2, f2), " ", r(w2, g2))
