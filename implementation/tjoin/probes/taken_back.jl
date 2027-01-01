# A membership taken back: does code whose inferred types were joined, or whose record was compared, by that membership follow?
# Each answer before and after `delete_membership`, against the same question asked fresh.      julia --project=<TraitWorld> taken_back.jl
using TraitWorld
@trait X begin; end
struct S end;      @implement X S
struct D <: X end; @implement X D
struct E <: X end; @implement X E
const U = Union{X,S}
# 1. inference joins S and X: X (S is a member). The test on the join
j(c, r) = (v = c == 1 ? S() : r[]; v isa X)
# 2. dispatch on the join
k(::X) = :member; k(::Any) = :other
jk(c, r) = (v = c == 1 ? S() : r[]; k(v))
# 3. through a loop
jl(n, r) = (v = r[]; for i in 1:n; v = S(); end; v isa X)
# 4. a tuple's tail (`tuplemerge`)
jt(c, r) = (t = c == 1 ? (S(), S()) : c == 2 ? (r[],) : (r[], r[], r[]); t[1] isa X)
# 5. two signatures no method covers, equal by the membership: is the second one's dependence kept?
q(::D, ::D, ::D) = 0; q(::S, ::S, ::S) = 1
two(r, u) = (q(r[1], r[1], r[1]), try; q(u[1], u[2], u[3]); catch e; e isa MethodError ? :none : rethrow(); end)
# 6. what a method's result is joined to
@noinline rj(c, r) = c == 1 ? S() : r[]
jr(c, r) = rj(c, r) isa X
r = Ref{X}(D()); vr = X[D()]; vu = U[S(), S(), D()]
ask() = (j(1, r), jk(1, r), jl(2, r), jt(1, r), two(vr, vu), jr(1, r))
println("inferred: ", Base.infer_return_type((c, r) -> c == 1 ? S() : r[], (Int, Ref{X})), ", ", Base.infer_return_type((c, r) -> c == 1 ? S() : r[], (Int, Base.RefValue{X})))
println("before:   ", ask())
delete_membership(X, S)
@eval q(::S, ::S, ::D) = 10
println("after:    ", @invokelatest(ask()))
println("expected: ", (false, :other, false, false, (0, 10), false), "   S() isa X: ", @invokelatest((() -> S() isa X)()))
