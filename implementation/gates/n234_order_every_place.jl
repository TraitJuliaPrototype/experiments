# Gate (compiler §5.2, §5.5; findings 552, 553, 554; stage s475's review): the order counts every closed type as a member of every
# trait, a type declared under a trait too; it is asked without an error where a bound rests on a type's membership; and a
# caller compiled before a trait joins a trait follows the order after it, where the methods name the two in lower bounds too.
#     julia --project=<TraitWorld> n234_order_every_place.jl
# project: TraitWorld
using TraitWorld
fails = 0; row(n, ok) = (println(ok ? "PASS " : "FAIL ", n); ok || (global fails += 1); nothing)
ms(a, b) = try (Base.invokelatest(Base.morespecific, a, b), Base.invokelatest(Base.morespecific, b, a)) catch e; typeof(e) end
at(f, x...) = try Base.invokelatest(f, x...) catch e; e isa MethodError ? (occursin("ambiguous", sprint(showerror, e)) ? :ambiguous : :none) : rethrow() end
@trait Q; @trait R; @trait X
struct HU end; @implement Q HU; struct HT end; struct SD <: Q end; struct V1 end; struct BV end; @implement X BV; @implement R BV
# 552: a type made while the order is asked, its bound a trait
struct Fi2{T<:Q,N} end
b(K) = Tuple{Q,Tuple{ntuple(_ -> Real, K)...},Any,ntuple(_ -> Int, K)...}
a552 = Tuple{Q,NTuple{N,Real},Fi2{HU,N},Vararg{Int,N}} where N
row("552, a bound that holds", ms(a552, b(3)) === (true, false))
delete_membership(Q, HU); row("552, its membership ended", ms(a552, b(4)) === (true, false)); @implement Q HU
# 553: a type declared under a trait counts under the others
row("553, one argument", ms(Tuple{SD}, Tuple{R}) === (true, false) && ms(Tuple{SD}, Tuple{Q}) === (true, false))
row("553, two arguments", ms(Tuple{Union{V1,R},SD}, Tuple{R,R}) === (true, false))
c(::Union{V1,R}, ::SD) = 1; c(::R, ::R) = 2; @implement R SD
row("553, a call at a member of both", at(c, BV(), SD()) === 1 && at(c, BV(), BV()) === 2)
# 554: a trait joins a trait, the methods name them in lower bounds
struct PH{T} end
j(::PH{T}) where {T>:Q} = :q; j(::PH{T}) where {T>:R} = :r
k(::PH{T}, ::S) where {S,T>:Union{Q,S}} = :q; k(::PH{T}, ::S) where {S,T>:Union{R,S}} = :r
j1() = j(PH{Any}()); j2() = j(PH{Union{Q,R}}()); k1() = k(PH{Any}(), 1)
calls = (j1, j2, k1); direct = (() -> at(j, PH{Any}()), () -> at(j, PH{Union{Q,R}}()), () -> at(k, PH{Any}(), 1))
all3(x) = all(f -> at(f) === x, calls) && all(f -> f() === x, direct)
row("554, before", all3(:ambiguous)); @implement Q R
row("554, R in Q", all3(:q)); delete_membership(Q, R)
row("554, R leaves Q", all3(:ambiguous)); @implement R Q
row("554, Q in R", all3(:r)); delete_membership(R, Q); row("554, Q leaves R", all3(:ambiguous))
fails == 0 || (println("n234_order_every_place: FAILED"); exit(1))
println("n234_order_every_place: OK")
