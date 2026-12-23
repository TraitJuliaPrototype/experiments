# Gate (compiler §5.2, §5.5; finding 533; stage s475's review): `x isa All{A, S}` for a value of an unknown type is no constant because
# no known type is a member of both. A call from an untyped compiled caller takes the method a direct call takes, before
# and after a type joins the trait. `Core.All{a, b}` at types known at run time alone is a type (finding 555).
#     julia --project=<TraitWorld> n233_isa_at_intersection.jl
# project: TraitWorld
using TraitWorld
fails = 0; row(n, ok) = (println(ok ? "PASS " : "FAIL ", n); ok || (global fails += 1); nothing)
abstract type AV end; struct AN <: AV end; struct AM <: AV end; struct AL <: AV end; struct GW end
@trait Gro; @trait Sto; @implement Gro AM; @implement Gro GW
f(::Core.All{AV,Gro}) = 1; f(::AV) = 4
g(::Core.All{Sto,Gro}) = 1; g(::Any) = 4
ref(f) = (r::Ref{Any}) -> f(r[]); refa(f) = (r::Ref{AV}) -> f(r[]); un(f) = x -> f(x); vec1(f) = (v::Vector{Any}) -> f(v[1])
every(f, x) = Any[Base.invokelatest(f, x), Base.invokelatest(un(f), x), Base.invokelatest(ref(f), Ref{Any}(x)), Base.invokelatest(vec1(f), Any[x]),
    (x isa AV ? (Base.invokelatest(refa(f), Ref{AV}(x)),) : ())...]
at(f, x, k) = all(==(k), every(f, x))
row("a member of both", at(f, AM(), 1)); row("no member of the trait", at(f, AN(), 4)); row("before it joins", at(f, AL(), 4))
row("two traits, no member of both", at(g, AM(), 4))
isa1(r) = r[] isa Core.All{AV,Gro}
row("isa, a value of an unknown type", (isa1(Ref{Any}(AM())), isa1(Ref{AV}(AM())), isa1(Ref{Any}(AN())), isa1(Ref{Any}(GW()))) === (true, true, false, false))
@implement Gro AL; @implement Sto AM
row("after it joins", at(f, AL(), 1)); row("two traits, after it joins", at(g, AM(), 1))
row("isa, after it joins", isa1(Ref{Any}(AL())))
delete_membership(Gro, AL); row("after it leaves", at(f, AL(), 4) && !isa1(Ref{Any}(AL())))
# `Core.All` applied at types the compiler does not know, in a process of its own (it died)
prog = "h(a, b) = Core.All{a,b}; @noinline k(r) = h(r[1], r[2]); print(k(Any[Int, Any]) === Int, k(Any[Real, Integer]) === Integer)"
row("Core.All at types known at run time", (try readchomp(pipeline(`$(Base.julia_cmd()) --startup-file=no -e $prog`; stderr = devnull)) catch; "died" end) == "truetrue")
# callers compiled before a membership: a method with a vararg that the call leaves empty (finding 556), and the trait at two places
v(::Gro) = 1; v(::AN, xs...) = 2; vw(r::Ref{Gro}) = v(r[]); vw(Ref{Gro}(AM()))
two(::Gro, ::Gro) = 1; t2(a, b) = two(a, b); no(f, x...) = try Base.invokelatest(f, x...) catch e; e isa MethodError ? 0 : rethrow() end
row("two places, before", no(t2, AM(), AN()) == 0)
@implement Gro AN
row("a vararg left empty, after it joins", vw(Ref{Gro}(AN())) == 2 && v(AN()) == 2)
row("two places, after it joins", (no(t2, AM(), AN()), no(two, AM(), AN())) == (1, 1))
delete_membership(Gro, AN)
row("two places, after it leaves", (no(t2, AM(), AN()), no(two, AM(), AN()), no((a, b) -> two(a, b), AM(), AN())) == (0, 0, 0))
fails == 0 || (println("n233_isa_at_intersection: FAILED"); exit(1))
println("n233_isa_at_intersection: OK")
