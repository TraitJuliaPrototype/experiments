# m424-review (E-824, finding 472): an application with several bounds, one of them met without a membership. What inference
# keeps, and the answers in the world before the membership and after its end.      several.jl
using TraitWorld
const CC = Core.Compiler
@trait Q
struct HT end
struct D{T<:Union{Nothing,Q},S<:Q} end
f() = D{Nothing,HT}
g() = D{HT,HT}
t(k) = try k(); "made" catch e; e isa TypeError ? "raises" : string(typeof(e)) end
w0 = Base.get_world_counter()
@implement Q HT
bad = 0; row(n, a, want) = (println(rpad(n, 44), a, a == want ? "" : "  WRONG, want $want"); a == want || (global bad += 1))
for (n, k) in ("D{Nothing,HT}" => f, "D{HT,HT}" => g)
    row(n * ", a member", t(k), "made"); ci = Base.method_instance(k, ()).cache
    println("    ", code_typed(k, ())[1][1].code, " edges ", ci.edges, " from world ", ci.min_world - w0, " after w0")
    row(n * ", in the world before", Base.invoke_in_world(w0, t, k), "raises")
end
delete_membership(Q, HT)
for (n, k) in ("D{Nothing,HT}" => f, "D{HT,HT}" => g); row(n * ", ended", Base.invokelatest(t, k), "raises"); end
println("several: ", bad == 0 ? "OK" : "FAILED"); exit(bad == 0 ? 0 : 1)
