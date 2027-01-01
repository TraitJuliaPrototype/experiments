# project: TraitWorld
# Gate (traits §5.13, compiler §4.5; E-1023): `W{Int,M}`, made while M was a member, is under W in every world. After `delete_membership` the relation,
# `isa`, the meets, dispatch and compiled code, compiled before or after, say so with one voice: a value made before is still a `W`. What asks the
# membership itself changes: a type cannot be made with M, a value of M is no `Marked`, and a signature that asks a `V` of M, or M, is left.
using TraitWorld
@trait Marked begin; end
struct M end; @implement Marked M
struct W{P, X<:Marked}; p::P; x::X; end
struct V{P, X}; p::P; x::X; end
abstract type AW{X<:Marked} end
struct C1{X<:Marked} <: AW{X}; x::X; end
const w = W(1, M()); const wf = W(1.0, M()); const c = C1(M()); const u = V(1, M()); const WM = typeof(w); const VS = V{P,X} where {P, X<:Marked}
f(::W) = :wrapper; f(::Any) = :any
g(::W{P,X}, ::P) where {P, X<:Marked} = :both; g(::Any, ::Any) = :any
h(::AW) = :super; h(::Any) = :any
k(::WM) = :exact; k(::W) = :wrapper
v(::V{P,X}) where {P, X<:Marked} = :tighter; v(::Any) = :any
wx(::W{Int,X}, ::X) where X<:Marked = :bound; wx(::Any, ::Any) = :any
xw(::X, ::W{Int,X}) where X<:Marked = :bound; xw(::Any, ::Any) = :any
@noinline some(r) = r[]
held() = (f(w), f(wf), g(w, 1), h(c), k(w), k(wf), w isa W, c isa AW, WM <: W, WM <: W{Int}, [w, wf] isa Vector{W{P,M} where P}, W[w, wf] isa Vector{W}, typeassert(w, W) === w, convert(W, w) === w)
split(r) = (f(some(r)), h(some(r)), some(r) isa W, some(r) isa AW, g(some(r), 1))      # types known in part: the lookup meets
wide(r, s) = g(some(r), some(s))
asked() = (v(u), u isa VS, M() isa Marked, wx(w, M()), xw(M(), w))
body(r) = (x = some(r); x isa W ? f(x) : :none)
rw = Ref{Union{WM,Int}}(w); rc = Ref{Union{typeof(c),Int}}(c); rj = Ref{W{P,M} where P}(w); ra = Ref{Any}(1); rn = Ref{Union{Int,String}}(1)
relation() = [WM <: W, typeof(c) <: AW, Tuple{WM} <: Tuple{W}, Vector{WM} <: Vector{<:W}, Base.subtype_declared(WM, W), Union{WM, W} === W, typejoin(WM, typeof(wf)) === (W{P,M} where P),
    typeintersect(WM, W) === WM, typeintersect(Tuple{WM,Any}, Tuple{W,Int}) === Tuple{WM,Int}, typeintersect(Tuple{WM,Any}, Tuple{W{P,X},P} where {P,X<:Marked}) === Tuple{WM,Int},
    typeintersect(W{P,M} where P, W{Int}) === WM, typeintersect(W{P,M} where P, W{Int8}) === (@isdefined(W8) ? W8 : W{Int8,M}), typeintersect(C1{M}, AW) === C1{M}, typeintersect(Vector{WM}, Vector{<:W}) === Vector{WM}]
const W8 = W{Int8,M}
H = (:wrapper, :wrapper, :both, :super, :exact, :wrapper, true, true, true, true, true, true, true, true)
say() = (held(), split(rw), split(rc), wide(rw, rn), wide(rj, ra), body(rw), body(rj))
fresh() = (Base.invokelatest(f, w), Base.invokelatest(g, w, 1), Base.invokelatest(h, c), Base.invokelatest(k, w), Base.invokelatest(isa, w, W), which(f, (WM,)).sig === Tuple{typeof(f), W}, which(g, (WM, Int)).sig <: Tuple{typeof(g), W, Any})
S = (H, (:wrapper, :any, true, false, :both), (:any, :super, false, true, :any), :both, :both, :wrapper, :wrapper); F = (:wrapper, :both, :super, :exact, true, true, true)
@assert say() == S && all(relation()) && fresh() == F
@assert asked() == (:tighter, true, true, :bound, :bound)
delete_membership(Marked, M)
@assert (@invokelatest say()) == S "code compiled before"
@assert (@invokelatest fresh()) == F "asked afresh"
@assert all(@invokelatest relation()) "the relation: $(@invokelatest relation())"
@assert (@invokelatest asked()) == (:any, false, false, :any, :any) "what asks the membership: $(@invokelatest asked())"
# code compiled after it
@eval say2() = ($(held)(), f(w), h(c), g(w, 1), w isa W, some(rw) isa W, f(some(rj)), g(some(rj), some(ra)), v(u), wx(w, M()), xw(M(), w))
@assert (@invokelatest say2()) == (H, :wrapper, :super, :both, true, true, :wrapper, :both, :any, :any, :any)
@assert (try; @eval(W{Int,M}); catch e; e; end) isa TypeError && (try; @invokelatest(W(2, M())); catch e; e; end) isa MethodError
# a method added at the wrapper is seen, and one at a tighter signature is not taken for it
@eval f(::W{Int}) = :partial
@assert (@invokelatest f(w)) === :partial && (@invokelatest say())[1][1] === :partial
# the membership declared again: all as in the beginning
@implement Marked M
@assert (@invokelatest asked()) == (:tighter, true, true, :bound, :bound) && all(@invokelatest relation()) && (@invokelatest W(2, M())) isa W{Int,M}
println("n422_a_membership_taken_back_moves_no_type: OK")
