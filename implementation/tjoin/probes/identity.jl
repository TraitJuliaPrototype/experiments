# Where C asks whether two types are the same one (`jl_types_equal`) and a membership answers yes.   julia --project=<TraitWorld> identity.jl
using TraitWorld
@trait X begin; end
struct S end;      @implement X S
struct D <: X end; @implement X D
const U = Union{X,S}
row(what, f) = (r = try; f(); catch e; first(split(sprint(showerror, e), '\n')); end; println(rpad(what, 44), " => ", r))
row("a field Tuple{U} redeclared Tuple{X}", () -> (@eval struct A1; f::Tuple{U}; end; @eval struct A1; f::Tuple{X}; end; fieldtype(@invokelatest(getglobal(Main, :A1)), 1)))
row("a field Union{X,S,Nothing} to Union{X,Nothing}", () -> (@eval struct A2; f::Union{X,S,Nothing}; end; @eval struct A2; f::Union{X,Nothing}; end; fieldtype(@invokelatest(getglobal(Main, :A2)), 1)))
row("a global Tuple{U} redeclared Tuple{X}", () -> (@eval global g1::Tuple{U}; @eval global g1::Tuple{X}; "no error, kept as $(Core.get_binding_type(Main, :g1))"))
# two specializations of one method, equal by the membership: the second takes the first's inferred result
@noinline h(x) = Base.inferencebarrier(1) === 1 ? x : x
c1(r) = h(r[]); c2(r) = h(r[]) isa X
rx = Ref{X}(D()); ru = Ref{U}(S())
row("h(::X), then h(::U)", () -> (Base.infer_return_type(h, (X,)), Base.infer_return_type(h, (U,))))
row("before", () -> (c1(rx), c2(ru)))
# two signatures no method covers: the second's record
q(::D, ::D, ::D) = 0; q(::S, ::S, ::S) = 1
two(r, u) = (q(r[1], r[1], r[1]), try; q(u[1], u[2], u[3]); catch e; e isa MethodError ? :none : rethrow(); end)
vr = X[D()]; vu = U[S(), S(), D()]
row("before", () -> two(vr, vu))
delete_membership(X, S); @eval q(::S, ::S, ::D) = 10
row("after: the member's `isa`, false", () -> @invokelatest c2(ru))
row("after: the new method, (0, 10)", () -> @invokelatest two(vr, vu))
