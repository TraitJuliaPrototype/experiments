# project: TraitWorld
# Gate (compiler §4.5; E-1017): where the runtime or the compiler asks whether two types are the same one, a membership does not answer. While S is
# in X, `Union{X,S} <: X` and the other way round, and `==` says so, yet they are two types: a struct's field and a global's type declared again, a
# membership and a declared signature beside another one, the inferred specializations of one method, and what the compiler records of two calls. What
# is recorded as one is missed once S leaves X. Under `--compile-by-facts=all` nothing is recorded for these calls: the product setting is the test.
using TraitWorld
const CC = Base.Compiler
@trait X begin; end
@trait Y begin; end
struct S end;      @implement X S
struct D <: X end; @implement X D
const U = Union{X,S}
@assert U == X && !Base.same_type(U, X) && Base.same_type(U, Union{S,X})
struct A1; f::Tuple{U}; end
struct A1; f::Tuple{X}; end
@assert fieldtype(A1, 1) === Tuple{X}
struct A2; f::Union{X,S,Nothing}; end
struct A2; f::Union{X,Nothing}; end
@assert fieldtype(A2, 1) === Union{X,Nothing}
global g::Tuple{U}
@assert (try; @eval(global g::Tuple{X}); "no error"; catch e; sprint(showerror, e); end) != "no error"
@noinline h(x) = Base.inferencebarrier(1) === 1 ? x : x
@assert (Base.infer_return_type(h, (X,)), Base.infer_return_type(h, (U,))) == (X, U)
# the compiler's own questions: two states, two calls recorded, a closure's result between two types
L = CC.fallback_lattice; P(T) = CC.PartialStruct(L, Base.RefValue{V} where V<:T, Any[Any])
@assert !CC.is_lattice_equal(L, P(X), P(U)) && !CC.is_lattice_equal(L, CC.Conditional(1, X, Any), CC.Conditional(1, U, Any))
e = Any[]; foreach(T -> CC.add_missing_edge!(e, Tuple{typeof(h),T}), (X, U, X)); @assert length(e) == 4
mi = first(Base.specializations(only(methods(h))))
@assert Core.OpaqueClosure{Tuple{},X} <: CC.opaque_closure_tfunc(L, CC.Const(Tuple{}), CC.Const(X), CC.Const(U), Any, Any[], mi)
# two declared signatures, and two memberships: the one taken back is the one named
function ds end
for T in (X, U, X); ccall(:jl_declare_signature, Cvoid, (Any, Any), ds, Core.svec(Tuple{typeof(ds),T}, Int, nothing, Main, :here, 1)); end
@assert length(typeof(ds).name.declared) == 2
@implement Y Vector{<:U}
@implement Y Vector{<:X}
delete_membership(Y, Vector{<:X})
@assert Vector{S} <: Y
# calls of one body at X and at Union{X,S}, compiled while S is in X: no method at a call, in both orders; two matches; two invokes
q(::D, ::D, ::D) = 0; q(::S, ::S, ::S) = 1
xu(r, u) = (q(r[1], r[1], r[1]), try; q(u[1], u[2], u[3]); catch e; e isa MethodError ? :none : rethrow(); end)
ux(r, u) = (try; q(u[1], u[2], u[3]); catch e; e isa MethodError ? :none : rethrow(); end, q(r[1], r[1], r[1]))
m(::Tuple{Any}, ::Any) = 0; m(::Tuple{Any}, ::Int) = 1
mm(t, u, i) = (m(t[], i[]), m(u[], i[]))
@noinline w(@nospecialize(t::Tuple{Any})) = Base.inferencebarrier(0)
iv(u, t) = (invoke(w, Tuple{Tuple{U}}, u[]), invoke(w, Tuple{Tuple{X}}, t[]))
vr = X[D()]; vu = U[S(), S(), D()]; rt = Ref{Tuple{X}}((D(),)); ru = Ref{Tuple{U}}((S(),)); ri = Ref{Any}(""); at = Ref{Tuple{Any}}((D(),))
ask() = (xu(vr, vu), ux(vr, vu), mm(rt, ru, ri), iv(at, at))
@assert ask() == ((0, :none), (:none, 0), (0, 0), (0, 0))
delete_membership(X, S)
q(::S, ::S, ::D) = 10
m(::Tuple{S}, ::Any) = 10
w(t::Tuple{X}) = 10
r = @invokelatest ask()
@assert r == ((0, 10), (10, 0), (0, 10), (0, 10)) "compiled before S left X: $r"
println("n408_a_membership_makes_no_types_equal: OK")
