# project: TraitWorld
# Gate (compiler §7.1, traits §5.10; E-1020, finding 1010): trait code that calls an operation gets a value within the declared result, at a
# known type too, or a `TypeError` that names the call, the member and the method. Where inference proves it there is no test. Plain code's call
# is Julia's. A member whose result is only not proved joins; one whose result cannot be within the declared one is refused.
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
ans(f, xs...) = try; Base.invokelatest(f, xs...); catch e; e; end
named(e, parts...) = e isa TypeError && (s = sprint(showerror, e); all(p -> occursin(p, s), parts))
tests(f, T) = count(s -> Meta.isexpr(s, :call) && s.args[1] == GlobalRef(Core, :_declared_result), only(code_typed(f, T; world = Base.get_world_counter()))[1].code)

module M
using TraitWorld
@trait_module
export Grow, gsz, Wrong, Right, Held, Elt, item, Bag, Row, direct, via, boxed, plus, effect, splat, kind, mk, Ty, ty, Pair1
@trait Grow begin
    gsz(x::Grow)::Int
end
struct Wrong{P}; x::P; end;  gsz(w::Wrong) = 1.5          # never within
struct Right; x::Int; end;   gsz(w::Right) = w.x          # proved
struct Held; x::Any; end;    gsz(h::Held) = h.x           # not proved
@implement Grow Wrong{P} where {P}
@implement Grow Right
@implement Grow Held
direct(x) = gsz(x)
via(x::Grow) = gsz(x)
boxed(v::Vector{Grow}) = gsz(v[1])
plus(h::Held) = gsz(h) + 1
effect(h::Held) = (gsz(h); :done)
splat(t) = gsz(t...)
@trait Elt{T} begin
    item(x::Elt{T}, i::Int)::T
end
struct Bag{T}; v::Vector{Any}; end;  item(b::Bag, i::Int) = b.v[i]
@implement Elt{T} Bag{T} where {T}
struct Row; v::Vector{Any}; end;     item(r::Row, i::Int) = r.v[i]
@trait Kind begin
    kind(::Type{Self})::Symbol
end
kind(::Type{Held}) = Ref{Any}("no")[]
@implement Kind Held
mk() = kind(Held)
first2(b) = item(b, 2)
# a trait with a type for a member: a tuple holds the type `Int` as a `DataType`
@trait Ty begin
    ty(x::Ty)::Symbol
end
ty(::Type{Int}) = :Int
@implement Ty Type{Int}
@trait Nx begin
    nx(x::Nx)::Tuple{Ty, Int}
end
struct Pair1; x::Any; end;  nx(p::Pair1) = (p.x, 1)
@implement Nx Pair1
each(v) = (n = 0; for x in v; n += ty(x) === :Int; end; n)
one1(p) = nx(p)
end
using .M

# a method that never returns within the declared result: at a known type the call raises, by its first use as before
e = ans(M.direct, Wrong(3))
ok(named(e, "gsz", "Wrong{Int64}", "the method", "a member of `Grow`", "gsz(::Grow)::Int64", "got a value of type Float64"), "direct(Wrong(3)): $(sprint(showerror, e))")
ok(ans(M.splat, (Wrong(3),)) isa TypeError, "splat((Wrong(3),))")
ok(ans(M.via, Wrong(3)) isa ImplementError, "via(Wrong(3))")
# one only not proved: joins; right values pass, a wrong one raises with the names, whatever the code knows of its type
ok(Held <: Grow && Bag{Int} <: Elt{Int}, "the members whose result is not proved")
for f in (M.direct, M.via, x -> M.boxed(Grow[x]), x -> M.splat((x,)))
    ok(ans(f, Held(3)) === 3, "$f(Held(3))")
    ok(named(ans(f, Held("a")), "gsz", "Held", "a member of `Grow`", "got a value of type String"), "$f(Held(\"a\")): $(sprint(showerror, ans(f, Held("a"))))")
end
ok(ans(M.plus, Held(3)) === 4 && ans(M.plus, Held(1.5)) isa TypeError, "plus")
ok(Base.infer_return_type(M.plus, (Held,)) === Int, "the code after the call is typed")
ok(ans(M.effect, Held("a")) === :done, "a call for its effect takes no value")
ok(ans(M.first2, Bag{Int}(Any[1, 2])) === 2 && named(ans(M.first2, Bag{Int}(Any[1, 2.0])), "item", "Bag{Int64}"), "a parameter's declared result")
ok(named(ans(M.mk), "kind", "Held"), "an operation at the type")
# proved: no test. Not proved: one
ok(tests(M.direct, (Right,)) == 0 && tests(M.direct, (Held,)) == 1 && tests(M.plus, (Held,)) == 1, "the tests in the code")
# the loop over a vector of trait values is proved; where the trait has a type for a member no tuple's type states the element, and the test asks it
ok(tests(M.each, (Vector{Grow},)) == 0 && tests(M.each, (Vector{Ty},)) <= 2 && ans(M.each, Ty[Int, Int]) === 2, "a loop over types")
ok(ans(M.one1, Pair1(Int)) === (Int, 1) && ans(M.one1, Pair1("a")) isa TypeError, "a tuple that holds a type")
# plain code: v1.13.2's meaning. A method with a trait in its signature is trait code in any module
plain(x) = gsz(x)
mine(x::Grow) = gsz(x)
ok(ans(plain, Wrong(3)) === 1.5 && ans(plain, Held("a")) == "a" && ans(gsz, Held("a")) == "a", "plain code")
ok(ans(mine, Held("a")) isa TypeError, "a method at the trait")
# the order does not matter: code compiled before the membership, and after the membership is taken back
ok(ans(M.first2, Row(Any[1, 2.0])) === 2.0, "no member yet")
@implement Elt{Int} Row
ok(ans(M.first2, Row(Any[1, 2.0])) isa TypeError && ans(M.first2, Row(Any[1, 2])) === 2, "a member declared after the code")
delete_membership(Elt{Int}, Row)
ok(ans(M.first2, Row(Any[1, 2.0])) === 2.0, "a membership taken back")
# what can not be within the declared result is refused where it is declared, and a method that would make it so
struct Never; end; M.gsz(::Never) = "no"
e = ans(() -> @eval @implement Grow Never)
ok(e isa ImplementError && occursin("infers its result as String, outside the declared Int", sprint(showerror, e)) && !(Never <: Grow), "a member that never returns within")
e = ans(() -> @eval M.gsz(::Held) = "no")
ok(e isa ImplementError && ans(M.direct, Held(3)) === 3, "a later method that never returns within")
println(fails == 0 ? "n410_a_declared_result_is_kept: OK" : "n410_a_declared_result_is_kept: FAILED: $fails"); fails == 0 || exit(1)
