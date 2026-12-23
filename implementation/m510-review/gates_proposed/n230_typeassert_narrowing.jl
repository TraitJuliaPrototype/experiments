# Gate, proposed with the fix of finding 527 (compiler §4.8): code that narrowed a value by a `typeassert` at a set ends when a type it left out joins the set.
#     julia --project=<TraitWorld> n230_typeassert_narrowing.jl          fails on dc97afb3f2 and on 377500eb5a (a wrong value, then a segmentation fault)
# project: TraitWorld
using TraitWorld, Test
@trait Q; struct A; v::Int; end; struct B; v::Float64; end; struct A2; v::String; end; struct B2; v::Int; end
struct H; u::Union{A,B}; end; struct H2; u::Union{A2,B2}; end; struct HN; u::Union{Nothing,A}; end
@implement Q A
@implement Q A2
call(f, x...) = try Base.invokelatest(f, x...) catch e; e isa TypeError ? :raises : rethrow() end
f(h) = (h.u::Q).v; s(r) = ((r[]::Q)::Union{A,B}).v; b(c) = (y = c ? A(1) : B(2.5); (y::Q).v); n(h) = (h.u::Q).v; t(r) = (r[]::Tuple{Q,Int})[2]
@test call(f, H(A(1))) === 1 && call(f, H(B(2.5))) === :raises && call(f, H2(A2("x"))) == "x" && call(f, H2(B2(7))) === :raises && call(b, false) === :raises && call(s, Ref{Any}(B(2.5))) === :raises
@test Base.return_types(n, (HN,)) == Any[Int]          # the narrowing stays
@implement Q B
@implement Q B2
@test call(f, H(B(2.5))) === 2.5 && call(b, false) === 2.5 && call(s, Ref{Any}(B(2.5))) === 2.5
@test call(f, H2(B2(7))) === 7
println("n230_typeassert_narrowing: OK")
