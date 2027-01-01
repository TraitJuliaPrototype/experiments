# project: TraitWorld
# Gate (traits §5.13, compiler §4.9; E-1023): what ordinary code does with values whose wrapper's bound a membership met: a vararg method, a method at
# `Type{<:W}`, keywords, a literal, `collect`, `copyto!`, a loop that carries many of them, inference of each. The same answers while M is a member, for
# a member by definition, and after the membership is taken back: a join of types that exist asks no membership, so it cannot raise.
using TraitWorld
@trait Marked begin; end
struct M end; struct D <: Marked end; @implement Marked M; @implement Marked D
struct W{P, X<:Marked}; p::P; x::X; end
struct Nest{X<:Marked, Y<:AbstractVector{X}}; y::Y; end       # a bound that names a parameter before it
struct Box{T}; x::T; end
mk(t) = (W(1, t), W(1.0, t), W("a", t), W('a', t), W(0x1, t))
va(xs::W{P,X}...) where {P, X<:Marked} = :va
va(xs...) = :any
vt(xs::Tuple{Vararg{W{P,X}}}) where {P, X<:Marked} = :vt
vt(xs) = :any
vx(xs::W...) = (:vx, length(xs)); vx(xs...) = :any
ty(::Type{W{P,X}}) where {P,X<:Marked} = (P, X); ty(::Type) = :any
ty2(::Type{T}) where T<:W = T; ty2(::Type) = :any
sp(x::W{P,X}) where {P, X<:Marked} = (P, X); sp(x) = :any
bx(x::Box{W{P,X}}) where {P,X<:Marked} = (P, X); bx(x) = :any
ne(x::Nest) = :nest; ne(x) = :any
ne2(x::Nest{X,Y}) where {X<:Marked, Y<:AbstractVector{X}} = (X, Y); ne2(x) = :any
kw(x::W; a = 1) = (:kw, a)
many(t, n) = n == 1 ? t[1] : n == 2 ? t[2] : n == 3 ? t[3] : n == 4 ? t[4] : t[5]
five(t, n) = (x = many(t, n); (x isa W, x))
lit(t) = [t[1], t[2]]
cl(t) = map(x -> x.p, collect(t))
function rows(T, t, i)
    S, U = typeof(t[1]), typeof(t[2])
    fs = (; va = () -> va(t[1], t[1]), va1 = () -> va(t[1]), vam = () -> va(t...), vt = () -> vt((t[1], t[1])), vt5 = () -> vt(t), vx = () -> vx(t...), ty = () -> ty(S), ty2 = () -> ty2(S), sp = () -> sp(t[1]), bx = () -> bx(Box(t[1])),
        ne = () -> ne(i), ne2 = () -> ne2(i), kw = () -> kw(t[1]; a = 2), five = () -> five(t, 3), lit = () -> lit(t), up = () -> (promote_type(S, U), Union{S, U}, typeintersect(S, U)), cl = () -> cl(t), coll = () -> collect(t),
        pair = () -> (J = typejoin(S, U); (Tuple{J,J} <: Tuple{W,W}, Vector{J} <: Vector{<:W}, J <: W)), tm = () -> Base.Compiler.tmerge(Base.Compiler.fallback_lattice, Union{map(typeof, t[1:4])...}, typeof(t[5])),
        infmany = () -> Base.infer_return_type(many, (typeof(t), Int)), inffive = () -> Base.infer_return_type(five, (typeof(t), Int)), inflit = () -> Base.infer_return_type(lit, (typeof(t),)), infcl = () -> Base.infer_return_type(cl, (typeof(t),)),
        meet = () -> typeintersect(typeof(i), Nest), decl = () -> Base.subtype_declared(typeof(i), Nest), copyto = () -> typeof(copyto!(Vector{W}(undef, 2), [t[1], t[1]])), sim = () -> typeof(similar([t[1]], 3)), ab = () -> typejoin(S, above[T]))
    map(f -> replace(try string(Base.invokelatest(f)) catch e; "raises " * sprint(showerror, e) end, Regex("\\b$T\\b") => "T"), fs)
end
same(what, a, b) = for k in keys(a); @assert a[k] == b[k] "$what, $k: $(a[k]) where a member by definition gives $(b[k])"; end
const mine = (mk(M()), Nest{M,Vector{M}}([M()])); const declared = (mk(D()), Nest{D,Vector{D}}([D()])); const above = Dict(T => W{<:Any,T} for T in (M, D))
const want = rows(D, declared...)
@assert !any(startswith("raises"), want) && want.ne == "nest" && want.pair == "(true, true, true)" "$want"
same("a member", rows(M, mine...), want)
delete_membership(Marked, M)
same("taken back", (@invokelatest rows(M, mine...)), want)
println("n424_values_of_a_taken_back_member_keep_their_joins: OK")
