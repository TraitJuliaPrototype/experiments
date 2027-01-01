# Where the compiler, or C beside it, asks with `==` (or `jl_types_equal`) whether two types are the same one, and a membership answers yes: what it
# then does not record is missed once the membership is taken back. Each row: the answer, the answer that is right, and whether they agree.
#     julia --project=<TraitWorld> recorded.jl
using TraitWorld
const CC = Base.Compiler
@trait X begin; end
@trait Y begin; end
struct S end;      @implement X S
struct D <: X end; @implement X D
const U = Union{X,S}
bad = 0
row(what, got, right) = (ok = got == right || got === right; ok || (global bad += 1); println(rpad(what, 66), ok ? " ok    " : " WRONG ", got, ok ? "" : "   right: $right"))
none(f, a...) = try; f(a...); catch e; e isa MethodError ? :none : rethrow(); end

# 1, 2. a call that no method covers, at X and at Union{X,S}, in both orders (`add_missing_edge!`, `store_backedges`)
q(::D, ::D, ::D) = 0; q(::S, ::S, ::S) = 1
xu(r, u) = (q(r[1], r[1], r[1]), try; q(u[1], u[2], u[3]); catch e; e isa MethodError ? :none : rethrow(); end)
ux(r, u) = (try; q(u[1], u[2], u[3]); catch e; e isa MethodError ? :none : rethrow(); end, q(r[1], r[1], r[1]))
vr = X[D()]; vu = U[S(), S(), D()]
row("1. no method, X first: before", xu(vr, vu), (0, :none)); row("2. no method, Union{X,S} first: before", ux(vr, vu), (:none, 0))
# 3. a call with one match that covers it, split at a union (`1, sig, match`)
struct A1 end; struct A2 end
@noinline g(::Union{A1,A2}, @nospecialize(t::Tuple{Any})) = Base.inferencebarrier(0)
sp(a, t, u) = (g(a[], t[]), g(a[], u[]))
ra = Ref{Union{A1,A2}}(A1()); rt = Ref{Tuple{X}}((D(),)); ru = Ref{Tuple{U}}((S(),))
row("3. a split call: before", sp(ra, rt, ru), (0, 0))
# 4. a call with two matches (`2, sig, match...`)
m(::Tuple{Any}, ::Any) = 0; m(::Tuple{Any}, ::Int) = 1
mm(t, u, i) = (m(t[], i[]), m(u[], i[]))
ri = Ref{Any}("")
row("4. two matches: before", mm(rt, ru, ri), (0, 0))
# 5. two `invoke`s of one method (`add_invoke_edge!`)
@noinline w(@nospecialize(t::Tuple{Any})) = Base.inferencebarrier(0)
iv(u, t) = (invoke(w, Tuple{Tuple{U}}, u[]), invoke(w, Tuple{Tuple{X}}, t[]))
at = Ref{Tuple{Any}}((D(),))
row("5. two invokes: before", iv(at, at), (0, 0))

delete_membership(X, S)
@eval begin
    q(::S, ::S, ::D) = 10
    g(::A1, ::Tuple{S}) = 10
    m(::Tuple{S}, ::Any) = 10
    w(t::Tuple{X}) = 10
end
ask() = begin
    row("1. after: the new method at (S, S, D)", xu(vr, vu), (0, 10)); row("2. after", ux(vr, vu), (10, 0))
    row("3. after: the new method at (A1, Tuple{S})", sp(ra, rt, ru), (0, 10))
    row("4. after: the new method at (Tuple{S}, Any)", mm(rt, ru, ri), (0, 10))
    row("5. after: the new method at Tuple{X}", iv(at, at), (0, 10))
end
@invokelatest ask()

# 6 to 10. the compiler's own functions, S in X again
@implement X S
parts() = begin
    sx, su = Tuple{typeof(q),X}, Tuple{typeof(q),U}
    L = CC.fallback_lattice
    PX, PU = Base.RefValue{T} where T<:X, Base.RefValue{T} where T<:U
    cond(T) = CC.Conditional(1, T, Any)
    row("6. is_lattice_equal of two Conditionals at X and Union{X,S}", CC.is_lattice_equal(L, cond(X), cond(U)), false)
    row("7. is_lattice_equal of two PartialStructs, bounds X and Union{X,S}", CC.is_lattice_equal(L, CC.PartialStruct(L, PX, Any[Any]), CC.PartialStruct(L, PU, Any[Any])), false)
    oc = CC.opaque_closure_tfunc(L, CC.Const(Tuple{}), CC.Const(X), CC.Const(U), Any, Any[], first(Base.specializations(first(methods(q)))))
    row("8. an opaque closure that returns from X to Union{X,S}: at X it is one", Core.OpaqueClosure{Tuple{},X} <: oc, true)
    late = CC.ReinferUtils.late_absences(nothing, Core.svec(su), Core.svec(sx, Core.methodtable))
    row("9. an absence recorded at X is not the one at Union{X,S}", late === nothing ? 0 : length(late), 4)
    e = Any[]; CC.add_missing_edge!(e, sx); CC.add_missing_edge!(e, su)
    row("10. the two calls recorded", length(e), 4)
end
@invokelatest parts()

# 11. two memberships of Y, at Vector{<:X} and at Vector{<:Union{X,S}}: the first taken back, the second stands (`jl_declare_membership`)
try
    @eval @implement Y Vector{<:U}
    @eval @implement Y Vector{<:X}
    @invokelatest row("11. both declared: Vector{S} in Y", @invokelatest((() -> Vector{S} <: Y)()), true)
    delete_membership(Y, Vector{<:X})
    @invokelatest row("11. the one at Vector{<:X} taken back: Vector{S} in Y", @invokelatest((() -> Vector{S} <: Y)()), true)
catch e
    row("11. two memberships", first(split(sprint(showerror, e), '\n')), true)
end
# 12. declared signatures of one function at X and at Union{X,S} (`jl_declare_signature`)
function ds end
for T in (X, U); ccall(:jl_declare_signature, Cvoid, (Any, Any), ds, Core.svec(Tuple{typeof(ds),T}, Int, nothing, Main, :here, 1)); end
row("12. declared signatures kept", length(typeof(ds).name.declared), 2)
println(bad, " wrong")
