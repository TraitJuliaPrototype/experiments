# project: TraitWorld
# Gate (compiler §4.8, §4.9; E-1017): inference's join of a member and its trait stays `Union{S, X}`. Dropped into the trait, no question
# would record the membership the drop rests on, and code compiled while it held would keep its answer after the membership is taken back.
using TraitWorld
@trait X begin; end
struct S end;      @implement X S
struct D <: X end; @implement X D
struct N{T}; next::T; end
j(c, r) = (v = c == 1 ? S() : r[]; v isa X)                                       # the join where two paths meet
k(::X) = :member; k(::Any) = :other
jk(c, r) = (v = c == 1 ? S() : r[]; k(v))
jl(n, r) = (v = r[]; for i in 1:n; v = S(); end; v isa X)                         # a loop's state
jt(c, r) = (t = c == 1 ? (S(), S()) : c == 2 ? (r[],) : (r[], r[], r[]); t[1] isa X)   # a tuple's tail
@noinline rj(c, r) = c == 1 ? S() : r[]
jr(c, r) = rj(c, r) isa X                                                         # a method's results
@noinline th(c, r) = c == 1 ? throw(S()) : c == 2 ? throw(r[]) : 0
je(c, r) = try; th(c, r); catch e; e isa X; end                                   # what is thrown
r = Ref{X}(D())
ask() = (j(1, r), jk(1, r), jl(2, r), jt(1, r), jr(1, r), je(1, r))
join1(c, r) = c == 1 ? S() : r[]
@assert Base.infer_return_type(join1, (Int, Base.RefValue{X})) === Union{S, X}
@assert ask() == (true, :member, true, true, true, true)
# inference ends where a loop grows types that hold the trait and its members
grow(n, r) = (v = r[]; for i in 1:n; v = i % 3 == 0 ? S() : i % 3 == 1 ? N(v) : (v, S()); end; v)
@assert Base.infer_return_type(grow, (Int, Base.RefValue{X})) isa Type
delete_membership(X, S)
@assert (@invokelatest ask()) == (false, :other, false, false, false, false)
println("n407_a_merge_keeps_the_member: OK")
