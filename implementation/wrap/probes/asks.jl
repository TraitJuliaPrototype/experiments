# project: TraitWorld
# Who asks whether a type is under a wrapper or a signature whose bound a membership met, and what each says: while M is a member, and after `delete_membership`.
using TraitWorld
const CC = Base.Compiler
@trait Marked begin; end
struct M end; @implement Marked M
struct W{P, X<:Marked}; p::P; x::X; end
struct V{P, X}; p::P; x::X; end
abstract type AW{X<:Marked} end
struct C1{X<:Marked} <: AW{X}; x::X; end
f(::W) = :wrapper; f(::Any) = :any
g(::W{Int}) = :partial; g(::Any) = :any
h(::AW) = :super; h(::Any) = :any
k(::W{Int,M}) = :exact; k(::W) = :wrapper
v(::V{P,X}) where {P, X<:Marked} = :tighter; v(::Any) = :any
callf(x) = f(x); callg(x) = g(x); callh(x) = h(x); callk(x) = k(x); callv(x) = v(x)
isaW(x) = x isa W; isaAW(x) = x isa AW; isV(x) = x isa (V{P,X} where {P, X<:Marked})
sd(a, b) = Base.subtype_declared(a, b)
const w = W(1, M()); const c = C1(M()); const u = V(1, M())
const WT = typeof(w); const CT = typeof(c); const VT = typeof(u); const VS = V{P,X} where {P, X<:Marked}
const WI = W{Int,X} where X<:Marked
q(f) = try string(f()) catch e; "raises " * first(split(sprint(showerror, e), '\n'), 1)[1]; end
inv(f, a...) = Base.invokelatest(f, a...)
function ask(title)
    println("== ", title)
    for (n, t) in (("WT <: W", () -> WT <: W), ("WT <: W{Int}", () -> WT <: W{Int}), ("WT <: WI", () -> WT <: WI), ("CT <: AW", () -> CT <: AW), ("VT <: VS", () -> VT <: VS), ("Vector{WT} <: Vector{<:W}", () -> Vector{WT} <: Vector{<:W}), ("Tuple{WT} <: Tuple{W}", () -> Tuple{WT} <: Tuple{W}),
        ("Type{WT} <: Type{<:W}", () -> Type{WT} <: Type{<:W}), ("All{Tuple{W,Any}}", () -> WT <: Union{W, Nothing}),
        ("declared WT, W", () -> sd(WT, W)), ("declared WT, W{Int}", () -> sd(WT, W{Int})), ("declared CT, AW", () -> sd(CT, AW)), ("declared VT, VS", () -> sd(VT, VS)),
        ("meet WT, W", () -> typeintersect(WT, W)), ("meet CT, AW", () -> typeintersect(CT, AW)), ("meet Tuple{WT,Any}, Tuple{W,Int}", () -> typeintersect(Tuple{WT,Any}, Tuple{W,Int})), ("meet Vector{WT}, Vector{<:W}", () -> typeintersect(Vector{WT}, Vector{<:W})), ("meet Ref{<:Any}, Ref{<:W} ", () -> typeintersect(Tuple{Ref{WT},Any}, Tuple{Ref{<:W},Int})),
        ("union WT, W", () -> Union{WT, W}), ("same_type of the union", () -> Base.same_type(Union{WT, W}, W)), ("W == W by the body", () -> (W{P,X} where {P, X<:Marked}) == W), ("same_type by the body", () -> Base.same_type(W{P,X} where {P, X<:Marked}, W)),
        ("typejoin WT, W", () -> typejoin(WT, W)), ("tmerge WT, W", () -> CC.tmerge(CC.fallback_lattice, WT, W)),
        ("morespecific Tuple{WT}, Tuple{W}", () -> Base.morespecific(Tuple{WT}, Tuple{W})), ("morespecific Tuple{W}, Tuple{WT}", () -> Base.morespecific(Tuple{W}, Tuple{WT})),
        ("w isa W", () -> w isa W), ("c isa AW", () -> c isa AW), ("u isa VS", () -> u isa VS),
        ("compiled isaW", () -> inv(isaW, w)), ("compiled isaAW", () -> inv(isaAW, c)), ("compiled isV", () -> inv(isV, u)),
        ("f(w)", () -> inv(f, w)), ("g(w)", () -> inv(g, w)), ("h(c)", () -> inv(h, c)), ("k(w)", () -> inv(k, w)), ("v(u)", () -> inv(v, u)),
        ("compiled f(w)", () -> inv(callf, w)), ("compiled g(w)", () -> inv(callg, w)), ("compiled h(c)", () -> inv(callh, c)), ("compiled k(w)", () -> inv(callk, w)), ("compiled v(u)", () -> inv(callv, u)),
        ("methods f(::WT)", () -> length(methods(f, (WT,)))), ("which f(::WT)", () -> which(f, (WT,)).sig), ("which k(::WT)", () -> which(k, (WT,)).sig),
        ("W{Int,M} written", () -> eval(:(W{Int,M}))), ("W(2, M())", () -> inv(W, 2, M())), ("convert(W, w)", () -> inv(convert, W, w) === w), ("W[w]", () -> typeof(Base.invokelatest(Base.getindex, W, w))), ("setindex", () -> (z = Vector{W}(undef, 1); inv(setindex!, z, w, 1); typeof(z))), ("field typed W", () -> typeof(eval(:(struct $(gensym(:F)); x::W; end))) ))
        println(rpad(n, 40), q(() -> inv(t)))
    end
end
ask("M a member"); delete_membership(Marked, M); ask("M taken back")
