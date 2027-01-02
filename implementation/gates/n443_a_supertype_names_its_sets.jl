# project: TraitWorld
# Gate (compiler §4.8; E-1032, finding 1256): `S <: Box{X}` names the set X by its supertype. The declared relation asks no membership on the way up to it, and code and
# dispatch that asked about S are ended by a membership of X, as where the question names X itself. Also where S names itself in its supertype (`S <: Two{S,X}`).
using TraitWorld
abstract type Box{T} end
abstract type Mid{T} <: Box{Vector{T}} end
@trait Shape begin; end
struct Circle end
struct SB <: Box{Shape} end                                         # the set in the supertype
struct SP{T} <: Box{Shape} end                                      # beside a parameter of its own
struct SM <: Mid{Shape} end                                         # two steps up, below a parameter
struct SR <: Box{Tuple{Vararg{Shape}}} end
abstract type Two{A,B} end
struct SN <: Two{SN,Shape} end                                      # names itself there, beside the set
struct SW{T} <: Two{Vector{SW{T}},Shape} end
abstract type Ch{T} <: Two{Ch{T},Shape} end
struct SC{T} <: Ch{SC{T}} end                                       # two names that lead to each other
struct PB <: Box{Int} end                                           # names no set
const cases = ((SB(), Box{Shape}, Box{T} where T>:Circle), (SP{Int}(), Box{Shape}, Box{T} where T>:Circle), (SM(), Mid{Shape}, Mid{T} where T>:Circle),
    (SM(), Box{Vector{Shape}}, Box{Vector{T}} where T>:Circle), (SR(), Box{Tuple{Vararg{Shape}}}, Box{T} where T>:Tuple{Circle}),
    (SN(), Two{SN,Shape}, Two{SN,T} where T>:Circle), (SW{Int}(), Two{Vector{SW{Int}},Shape}, Two{Vector{SW{Int}},T} where T>:Circle),
    (SC{Int}(), Two{Ch{SC{Int}},Shape}, Two{Ch{SC{Int}},T} where T>:Circle))
for (k, (_, _, B)) in enumerate(cases)
    @eval $(Symbol(:is, k))(x) = x isa $B
    @eval $(Symbol(:me, k))(x::$B) = :fits
    @eval $(Symbol(:me, k))(x) = :other
    @eval $(Symbol(:st, k))(x) = $(Symbol(:me, k))(x[])
end
put(b::Box{T}, x::T) where T = :fits; put(b, x) = :other
putr(b, x) = put(b[], x[]); putk(b, x) = put(b, x)
f(s, k) = getfield(@__MODULE__, Symbol(s, k))
function check(n, want, related = true)
    for (k, (v, D, B)) in enumerate(cases)
        S = typeof(v)
        got = (f(:is, k)(v), f(:me, k)(v), f(:st, k)(Ref{Any}(v)), S <: B, D <: B)
        w = want ? (true, :fits, :fits, true, true) : (false, :other, :other, false, false)
        @assert got === w "$n, $S and $B: $got"
        @assert !Base.subtype_declared(S, B) && !Base.subtype_declared(D, B) "$n: by declared types $S is no $B"
        @assert Base.subtype_declared(S, D) && !Base.same_type(Union{S,B}, B) && typejoin(S, B) === typejoin(D, B) "$n: $S, $B: $(typejoin(S, B)), $(typejoin(D, B))"
        @assert typeintersect(S, B) === (want ? S : typeintersect(S, B))
    end
    related || return                                               # a method that relates two arguments keeps its yes (finding 934)
    p = (putk(SB(), Circle()), putr(Ref{Any}(SB()), Ref{Any}(Circle())), (SB(), Circle()) isa (Tuple{Box{T},T} where T))
    @assert p === (want ? (:fits, :fits, true) : (:other, :other, false)) "$n: $p"
    @assert putk(PB(), 1) === :fits && putk(PB(), Circle()) === :other
end
check("before", false)
@implement Shape Circle
Base.invokelatest(check, "a member", true)
delete_membership(Shape, Circle)
Base.invokelatest(check, "taken back", false, false)
@implement Shape Circle
Base.invokelatest(check, "a member again", true)
println("n443_a_supertype_names_its_sets: OK")
