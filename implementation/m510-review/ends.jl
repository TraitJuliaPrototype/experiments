# m510-review: the loops without their caps of 16 and 64: chains of 200 sets, a lattice, sets in a circle through families, bounds nested.   ends.jl
using TraitWorld
sy(p, i) = Symbol(p, i); wrong = 0; chk(n, a, b) = (a == b || (global wrong += 1; println(n, " got ", a, " expected ", b, "  WRONG")))
struct A end; struct B end; struct Bx{T} end
N = 200; for i in 1:N; @eval @trait $(sy(:S, i)); end
@eval f(x::$(sy(:S, N))) = 1; f(x) = 0; g(x) = f(x); chk("before", Base.invokelatest(g, A()), 0)
t = @elapsed for i in 1:N-1; @eval @implement $(sy(:S, i + 1)) $(sy(:S, i)); end
t1 = @elapsed @eval @implement S1 A; chk("a chain of 200", Base.invokelatest(g, A()), 1); chk("outside", Base.invokelatest(g, B()), 0)
delete_membership(S1, A); chk("the chain, its foot taken out", Base.invokelatest(g, A()), 0)
@implement S1 A; @eval delete_membership($(sy(:S, 101)), $(sy(:S, 100))); chk("the chain cut at 100", Base.invokelatest(g, A()), 0)
println("chain: ", round(t, digits = 2), " s; a member at its foot ", round(t1, digits = 3), " s")
# a family at each of 80 sets, each bounded by the one before
for i in 1:80; @eval @trait $(sy(:L, i)); @eval struct $(sy(:W, i)){T} end; end
for i in 2:80; @eval @implement $(sy(:L, i)) $(sy(:W, i)){T} where {T<:$(sy(:L, i - 1))}; end
D = A; for i in 2:80; global D = Core.apply_type(getfield(@__MODULE__, sy(:W, i)), D); end
h() = D <: L80; @eval h() = $D <: L80; chk("80 levels, before", Base.invokelatest(h), false)
t2 = @elapsed @implement L1 A; chk("80 levels", Base.invokelatest(h), true); chk("80 levels, asked at run time", Base.invokelatest(<:, D, L80), true)
delete_membership(L1, A); chk("80 levels, the foot taken out", Base.invokelatest(h), false); println("80 levels: the member ", round(t2, digits = 3), " s")
# families that lead back to their own set
@trait C1; @trait C2; @implement C1 Vector{T} where {T<:C2}; @implement C2 Bx{T} where {T<:C1}
k() = Vector{Bx{Vector{Bx{Vector{B}}}}} <: C1; chk("a circle, before", Base.invokelatest(k), false)
t3 = @elapsed @implement C2 B; chk("a circle", Base.invokelatest(k), true); delete_membership(C2, B); chk("a circle, taken out", Base.invokelatest(k), false); println("a circle: the member ", round(t3, digits = 3), " s")
println("ends: wrong ", wrong)
