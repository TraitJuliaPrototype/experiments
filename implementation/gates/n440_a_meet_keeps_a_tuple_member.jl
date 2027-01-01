# project: TraitWorld
# Gate (compiler §4.7; E-1032, finding 1247): a tuple type is covariant, so `Tuple{Any}` holds the member `Tuple{Int}` of a set that it is not in itself.
# What is in both is in their meet, and code compiled behind `::Tuple{Any}` calls the method that a direct call gets, before and after the membership.
using TraitWorld
@trait One begin; end
@trait Many begin; end
@trait Pair2{T} begin; end
@trait Up begin; end
@trait In{U} begin; end
@trait Late begin; end
@implement One Tuple{Int}
@implement Many Tuple{Int,Vararg{String}}
@implement Pair2{T} Tuple{T,T} where {T<:Number}
@implement Up One                                                   # a member by way of a set
@implement In{U} Tuple{Int,U} where {U<:Real}                       # an input that the member gives
const sets = (One, Many, Pair2, Pair2{Int}, Pair2{String}, Up, In, In{Float64}, In{<:Integer}, Late)
const types = Any[Tuple, Tuple{Any}, Tuple{Integer}, Tuple{Int}, Tuple{String}, Tuple{Any,Any}, Tuple{Integer,Real}, Tuple{Vararg{Any}}, Tuple{Vararg{Integer}}, NTuple{2,Any}, Tuple{Any,Vararg{Any}},
    Tuple{T,T} where T, Tuple{T} where T, Tuple{T,Vararg{T}} where T, Union{Tuple{Any},Nothing}, Union{Tuple{Integer},Tuple{Any,Any}}, Any]
const values = Any[(), (1,), ("a",), (1, 2), (1, 2.0), (1.0, 1.0), (1, "a"), (1, "a", "b"), (Int8(1),), (1, UInt8(2)), nothing]
held() = for T in types, X in sets, v in values
    (v isa T && v isa X) || continue
    M = typeintersect(T, X); N = typeintersect(X, T)
    @assert v isa M && v isa N "$v is in $T and in $X, not in their meet: $M, $N"
end
held()
# no more than can be: no part of these is a member
@assert typeintersect(Tuple{String}, One) === Union{} && typeintersect(Tuple{Any,Any}, One) === Union{} && typeintersect(Tuple{String,Any}, Many) === Union{} && typeintersect(Tuple{Any,Any}, Pair2{String}) === Union{}
@assert typeintersect(Tuple{Any}, One) === Tuple{Any} && typeintersect(Tuple{Int}, One) === Tuple{Int}
# dispatch: behind a declared type, and by itself
one(::One) = :member; one(::Any) = :other
many(::Many) = :member; many(::Any) = :other
pair(::Pair2{T}) where T = T; pair(::Any) = :other
late(::Late) = :member; late(::Any) = :other
b1(r) = one(r[]::Tuple{Any}); b2(r) = many(r[]::Tuple{Any,Vararg{Any}}); b3(r) = pair(r[]::Tuple{Any,Any}); b4(r) = late(r[]::Tuple{Any}); i4(r) = (r[]::Tuple{Any}) isa Late
rows() = for (b, f, vs) in ((b1, one, Any[(1,), ("a",)]), (b2, many, Any[(1,), (1, "a"), (1, 2)]), (b3, pair, Any[(1, 2), (1.0, 1.0), (1, 2.0), ("a", "a")]), (b4, late, Any[(1,), ("a",)])), v in vs
    x, y = Base.invokelatest(b, Ref{Any}(v)), Base.invokelatest(f, v)
    @assert x === y "$f($v): $x behind the declared type, $y by itself"
end
rows(); @assert b1(Ref{Any}((1,))) === :member && b4(Ref{Any}((1,))) === :other && !i4(Ref{Any}((1,)))
@implement Late Tuple{Int}
rows(); held(); @assert @invokelatest(b4(Ref{Any}((1,)))) === :member && @invokelatest(i4(Ref{Any}((1,))))
delete_membership(Late, Tuple{Int})
rows(); held(); @assert @invokelatest(b4(Ref{Any}((1,)))) === :other && !@invokelatest(i4(Ref{Any}((1,))))
println("n440_a_meet_keeps_a_tuple_member: OK")
