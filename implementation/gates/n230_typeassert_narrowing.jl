# Gate for finding 527 (compiler §4.8): code that narrowed a value by a meet with a set, at a `typeassert`, an `invoke`, a store, a
# tuple's element or a method's argument, ends when a type the meet left out joins the set; what it can record stays narrow.
#     julia --project=<TraitWorld> n230_typeassert_narrowing.jl          fails on c7ca8b0cfd (a wrong value, then a segmentation fault)
# project: TraitWorld
using TraitWorld, Test
@trait Q; @trait R0; @trait P{T}
struct A; v::Int; end; struct B; v::Float64; end; struct A2; v::String; end; struct B2; v::Int; end; struct W{T}; v::T; end
struct H; u::Union{A,B}; end; struct H2; u::Union{A2,B2}; end; struct HN; u::Union{Nothing,A}; end; struct HW; u::Union{A,W{Float64}}; end
mutable struct T1; t::Tuple{Union{A,B},Int}; end; mutable struct T2; t::Tuple{Vararg{Union{A,B}}}; end; mutable struct T3; t::Union{Tuple{A,Int},Tuple{B,Int}}; end
mutable struct V1; t::Vector{<:Union{A,B}}; end; mutable struct V2; t::Union{Vector{A},Vector{B}}; end; mutable struct Y1; t::Union{Type{A},Type{B}}; end
@implement Q A
@implement Q A2
@implement P{Int} A
call(f, x...) = try Base.invokelatest(f, x...) catch e; e isa TypeError ? :raises : rethrow() end
val(x::Q) = x.v
f(h) = (h.u::Q).v; f2(h) = (h.u::Q).v; n(h) = (h.u::Q).v; w(h) = (h.u::Q).v
s(r) = ((r[]::Q)::Union{A,B}).v; b(c) = (y = c ? A(1) : B(2.5); (y::Q).v); z(h) = ((h.u::R0)::Q).v
t1(r) = (r.t::Tuple{Q,Int})[1].v; t2(r) = (r.t::Tuple{Vararg{Q}})[1].v; t3(r) = (r.t::Tuple{Q,Int})[1].v
v1(r) = (r.t::Vector{<:Q})[1].v; v2(r) = (r.t::Vector{<:Q})[1].v; y1(r) = (r.t::Type{<:Q}) === B
i(h) = invoke(val, Tuple{Q}, h.u); global gq::Q = A(1); g(h) = setglobal!(@__MODULE__, :gq, h.u).v; p(h) = (h.u::P{Int}).v
c1(x::Tuple{Q,Int}) = x[1].v; c1(x) = :raises; k1(r) = c1(r.t); c2(x::Vector{<:Q}) = x[1].v; c2(x) = :raises; k2(r) = c2(r.t)      # a call whose methods stay
hb = H(B(2.5)); a = A(1); vb = B(2.5)
const CASES = Any[(f, hb, 2.5), (s, Ref{Any}(vb), 2.5), (b, false, 2.5), (t1, T1((vb, 1)), 2.5), (t2, T2((vb, a)), 2.5), (t3, T3((vb, 1)), 2.5), (z, hb, 2.5),
    (v1, V1([vb]), 2.5), (v2, V2([vb]), 2.5), (y1, Y1(B), true), (i, hb, 2.5), (g, hb, 2.5), (p, hb, 2.5), (w, HW(W(2.5)), 2.5), (k1, T1((vb, 1)), 2.5), (k2, V1([vb]), 2.5)]
@testset "narrowed, then joined" begin
    @test call(f, H(A(1))) === 1 && call(f2, H2(A2("x"))) == "x" && call(f2, H2(B2(7))) === :raises
    for (k, x, _) in CASES
        @test (k, call(k, x)) === (k, :raises)
    end
    # the narrowing stays where the pair is recorded, or no type can join
    @test Base.return_types(n, (HN,)) == Any[Int] && Base.return_types(f, (H,)) == Any[Int] && Base.return_types(t1, (T1,)) == Any[Int]
    @test Base.return_types(t3, (T3,)) == Any[Int] && Base.return_types(b, (Bool,)) == Any[Int] && Base.return_types(w, (HW,)) == Any[Int]
end
@implement Q B
@implement Q B2
@implement R0 B
@implement P{Int} B
@implement Q W{T} where {T}
@testset "after the memberships" begin
    @test call(f2, H2(B2(7))) === 7
    for (k, x, r) in CASES
        @test (k, call(k, x)) === (k, r)
    end
end
println("n230_typeassert_narrowing: OK")
