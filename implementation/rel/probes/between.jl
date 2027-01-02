# Finding 1248, not repaired: a gate for the day it is (it passes on julia `rel-rest`, as n445 there, and fails here and on the base). A variable between X and X stands for X alone. `Vector{T} where X<:T<:X` is `Vector{X}`: what is under, above and in the one is
# so for the other, and a type between X and X by memberships (`Union{X,S}`, with S in X) is not X in an invariant position.
using TraitWorld
@trait X begin; end
@trait Y <: X begin; end
@trait In{U} begin; end
@implement X Int
struct W{T<:X} end
struct Two{A,B} end
const pairs = Any[(Vector{T} where X<:T<:X, Vector{X}), (Vector{T} where Union{X,Int}<:T<:Union{X,Int}, Vector{Union{X,Int}}), (W{T} where X<:T<:X, W{X}),
    (Tuple{T,Vector{T}} where X<:T<:X, Tuple{X,Vector{X}}), (Two{T,T} where X<:T<:X, Two{X,X}), (Two{T,Q} where Q where X<:T<:X, Two{X,Q} where Q),
    (Vector{Vector{T}} where X<:T<:X, Vector{Vector{X}}), (Type{T} where X<:T<:X, Type{X}), (Vector{T} where In{Int}<:T<:In{Int}, Vector{In{Int}}), (Vector{T} where Vector{X}<:T<:Vector{X}, Vector{Vector{X}}),
    (Vector{T} where Vector{<:X}<:T<:Vector{<:X}, Vector{Vector{<:X}})]
const others = Any[Vector{X}, Vector{Union{X,Int}}, Vector{Union{X,Y}}, Vector{Int}, Vector{Y}, Vector{<:X}, Vector{T} where T>:X, Vector{T} where T>:Int, Vector{T} where Y<:T<:X, Vector, Vector{Any}, W{X}, W{Union{X,Int}}, W{Int}, W,
    Tuple{X,Vector{X}}, Tuple{Int,Vector{X}}, Tuple{Int,Vector{Int}}, Tuple{Int,Vector{Union{X,Int}}}, Tuple{T,Vector{T}} where T, Two{X,X}, Two{X,Union{X,Int}}, Two{Union{X,Int},Union{X,Int}}, Two{T,T} where T, Two{X,Int},
    Vector{Vector{X}}, Vector{Vector{Union{X,Int}}}, Vector{Vector{T} where X<:T<:X}, Vector{<:Vector}, Vector{Vector{<:X}}, Vector{Vector{<:Union{X,Int}}}, Vector{Vector{<:Union{X,Y}}}, Type{X}, Type{Union{X,Int}}, Type{Int}, Type, Vector{In{Int}}, Vector{Union{In{Int},Int}}, first.(pairs)..., Any]
const values = Any[X[], Union{X,Int}[], Int[], Vector{X}[], Vector{Union{X,Int}}[], X, Union{X,Int}, Int, Two{X,X}(), Two{X,Union{X,Int}}(), Two{Union{X,Int},X}(), (1, X[]), (1, Union{X,Int}[]), W{X}(), W{Union{X,Int}}()]
for (R, P) in pairs
    @assert Base.same_type(R, P) && R == P "$R, $P"
    for o in others
        for rel in (<:, Base.subtype_declared, Base.same_type)
            rel === Base.same_type && (o isa UnionAll) && continue
            @assert rel(o, R) === rel(o, P) "$o, $R: $(rel(o, R)); $P: $(rel(o, P)) ($rel)"
            @assert rel(R, o) === rel(P, o) "$R, $o: $(rel(R, o)); $P: $(rel(P, o)) ($rel)"
        end
    end
    for v in values
        @assert (v isa R) === (v isa P) "$v isa $R: $(v isa R), isa $P: $(v isa P)"
    end
end
@assert !(Vector{Union{X,Int}} <: (Vector{T} where X<:T<:X)) && Tuple{Int} <: (Tuple{T} where X<:T<:X) && Vector{Union{X,Int}} <: (Vector{T} where T<:X)
g(::Vector{T}) where {X<:T<:X} = T; g(::Any) = :other
@assert g(X[]) === X && g(Union{X,Int}[]) === :other
println("between: OK")
