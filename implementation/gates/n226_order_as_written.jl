# Gate (compiler §5.2; findings 475, 476; stage s475): the order of two methods reads the declared supertypes and the
# supertraits, no type's membership. Two methods equal through a membership alone are two methods, in either order of
# definition; an answer that a call got while a type was a member does not outlive the membership; a union is as specific as
# its least specific part; and the order at one argument, over every type of a small universe, runs in no circle and is
# transitive wherever plain Julia's own rule for unions of closed types has no part in it.
#     julia --project=<TraitWorld> n226_order_as_written.jl
# project: TraitWorld
using TraitWorld
fails = 0; row(n, ok) = (println(ok ? "PASS " : "FAIL ", n); ok || (global fails += 1); nothing)
why(e) = occursin("ambiguous", sprint(showerror, e)) ? :ambiguous : :none
@trait S226; @trait T226; @trait Sub226; @implement S226 Sub226
struct A; end; @implement S226 A
struct E; end; @implement S226 E
struct B; end; @implement S226 B; @implement T226 B
struct D; end; @implement Sub226 D
struct L; end
amb(f, x) = try Base.invokelatest(f, x) catch e; e isa MethodError ? why(e) : rethrow() end
dyn(f) = (r::Vector{Any}) -> f(r[1])                     # dispatches at run time
via(f, x) = try Base.invokelatest(dyn(f), Any[x]) catch e; e isa MethodError ? why(e) : rethrow() end
both(f, x) = (a = amb(f, x); a === via(f, x) ? a : (a, via(f, x)))
# 475: equal through a membership is not the same method
a1(::Union{S226,E}) = 1; a1(::S226) = 2
a2(::S226) = 2; a2(::Union{S226,E}) = 1
a3(::S226) = 2; a3(::Union{S226,Sub226}) = 1
a4(::S226) = 2; a4(x::S226) = 1
for (n, f, k, x) in (("the union first", a1, 2, E()), ("the set first", a2, 2, E()), ("a subset in the union", a3, 2, D()), ("the same as written", a4, 1, E()))
    row("475, $n: methods", length(methods(f)) == (f === a4 ? 1 : 2))
    row("475, $n: at the member", both(f, x) === k); row("475, $n: at another", both(f, A()) === k)
end
# 476: the order rests on no membership of a type, so none outlives one
b1(::Union{S226,E}) = 1; b1(::Union{S226,Int}) = 2
b2(::Union{S226,L}) = 1; b2(::Union{S226,Int}) = 2
row("476, before the end", (both(b1, A()), both(b1, 1), both(b1, E())) === (:ambiguous, 2, :ambiguous))
row("476, before the join", (both(b2, A()), both(b2, 1), both(b2, L())) === (:ambiguous, 2, 1))
delete_membership(S226, E); @implement S226 L
row("476, after the end", (both(b1, A()), both(b1, 1), both(b1, E())) === (:ambiguous, 2, 1))
row("476, after the join", (both(b2, A()), both(b2, 1), both(b2, L())) === (:ambiguous, 2, :ambiguous))
row("475, after the end", (both(a1, E()), both(a2, E()), both(a1, A()), both(a2, A())) === (1, 1, 2, 2))
# a union against a set and against a closed type
u1(::Union{T226,L}) = 1; u1(::S226) = 2
u2(::Number) = 1; u2(::Union{Int,S226}) = 2
row("a union with a part not ordered", (both(u1, B()), both(u1, L()), both(u1, A())) === (:ambiguous, :ambiguous, 2))
row("a closed type before a union with a set", (both(u2, 1), both(u2, 1.0), both(u2, A())) === (1, 1, 2))
# variables that bound one another, against the method kept for the erased form (n213)
struct Bx{T}; x::T; end
v1(x::S, y::Z) where {X<:Union{Bx{<:S226},Vector{<:S226}},S<:X,Z>:S} = 1; v1(x::S, y::Z) where {X<:S226,S<:X,Z>:S} = 2
m1 = Base.morespecific(Tuple{typeof(v1),S,Z} where {X<:Union{Bx{<:S226},Vector{<:S226}},S<:X,Z>:S}, Tuple{typeof(v1),S,Z} where {X<:S226,S<:X,Z>:S})
row("a closed bound before a set's, with a variable above", m1)
w1(x::S) where {S} = 1; w1(@nospecialize(x)) = 2; w1(x::Union{S226,Int}...) = 3
row("`Any` after every set, as a variable's bound too", (both(w1, 1), both(w1, B()), both(w1, "s")) === (3, 3, 2))
# the order at one argument, by brute force
abstract type AV end; abstract type AW <: AV end; struct V <: AW end; @implement S226 V
let N = Any[Any, A, B, L, V, AW, AV, S226, T226, Sub226], At = Any[Core.All{S226,T226}, Core.All{AV,S226}]
    U = unique(Any[N; At; [Union{a,b} for a in N for b in N if a !== b]; [Union{a,b} for a in At for b in (A, T226, AV)]])
    closed(t) = t isa Union ? closed(t.a) && closed(t.b) : !(t === S226 || t === T226 || t === Sub226 || t in At)
    s = [Tuple{typeof(sin),t} for t in U]; M = [Base.morespecific(a, b) for a in s, b in s]; c = map(closed, U); I = eachindex(U)
    # an order between closed types that some part does not have is plain Julia's own
    own(i, j) = U[j] !== Any && c[i] && c[j] && !all(x -> any(y -> x <: y, Base.uniontypes(U[j])), Base.uniontypes(U[i]))
    circles = count(M[i,j] && M[j,k] && M[k,i] && !(c[i] && c[j] && c[k]) for i in I, j in I, k in I)
    gaps = count(i != k && M[i,j] && M[j,k] && !M[i,k] && !(c[i] && c[j] && c[k]) && !own(i, j) && !own(j, k) for i in I, j in I, k in I)
    row("$(length(U)) types: circles $circles, chains not transitive $gaps", circles == 0 && gaps == 0)
end
fails == 0 || (println("n226_order_as_written: FAILED"); exit(1))
println("n226_order_as_written: OK")
