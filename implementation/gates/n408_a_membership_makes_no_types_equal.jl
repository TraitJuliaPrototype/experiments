# project: TraitWorld
# Gate (compiler §4.5; E-1017): where the runtime asks whether two types are the same one, a membership does not answer. While S is in X,
# `Union{X,S} <: X` and the other way round, yet they are two types: a struct's field and a global's type declared again, the inferred
# specializations of one method, and the record of a call that no method covers.
using TraitWorld
@trait X begin; end
struct S end;      @implement X S
struct D <: X end; @implement X D
const U = Union{X,S}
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
q(::D, ::D, ::D) = 0; q(::S, ::S, ::S) = 1
two(r, u) = (q(r[1], r[1], r[1]), try; q(u[1], u[2], u[3]); catch e; e isa MethodError ? :none : rethrow(); end)
vr = X[D()]; vu = U[S(), S(), D()]
@assert two(vr, vu) == (0, :none)
delete_membership(X, S)
q(::S, ::S, ::D) = 10
@assert (@invokelatest two(vr, vu)) == (0, 10)
println("n408_a_membership_makes_no_types_equal: OK")
