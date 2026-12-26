# P03: specificity at traits. The rule (traits §6.2): at each argument a closed type other than Any is more specific
# than a trait. What it says inside a type's parameter, at a where variable, in a tuple, at a union.
include("common.jl")
@trait Sh begin end
struct C <: Real; x::Int; end        # a closed supertype: Real
@implement Sh C
c = C(1)
f1(::Sh) = :trait;                 f1(::Real) = :closed
f2(::Vector{<:Sh}) = :trait;       f2(::Vector{<:Real}) = :closed
f3(::Type{<:Sh}) = :trait;         f3(::Type{<:Real}) = :closed
f4(x::T) where {T <: Sh} = :trait; f4(x::T) where {T <: Real} = :closed
f5(::Tuple{Sh}) = :trait;          f5(::Tuple{Real}) = :closed
f6(::Ref{<:Sh}) = :trait;          f6(::Ref{<:Real}) = :closed
f7(::Sh, ::Any) = :trait;          f7(::Any, ::Real) = :closed
f8(::Union{Sh, Nothing}) = :trait; f8(::Real) = :closed
f9(::AbstractVector{<:Sh}) = :trait; f9(::Vector) = :closed
f10(::Sh...) = :trait;             f10(::Real...) = :closed
f11(::Pair{<:Sh, Int}) = :trait;   f11(::Pair{<:Real, <:Any}) = :closed
tr(() -> f1(c), "f1(::Sh) | f1(::Real)")
tr(() -> f2([c]), "f2(::Vector{<:Sh}) | (::Vector{<:Real})")
tr(() -> f3(C), "f3(::Type{<:Sh}) | (::Type{<:Real})")
tr(() -> f4(c), "f4(::T<:Sh) | (::T<:Real)")
tr(() -> f5((c,)), "f5(::Tuple{Sh}) | (::Tuple{Real})")
tr(() -> f6(Ref(c)), "f6(::Ref{<:Sh}) | (::Ref{<:Real})")
tr(() -> f7(c, c), "f7(::Sh,::Any) | (::Any,::Real)")
tr(() -> f8(c), "f8(::Union{Sh,Nothing}) | (::Real)")
tr(() -> f9([c]), "f9(::AbstractVector{<:Sh}) | (::Vector)")
tr(() -> f10(c, c), "f10(::Sh...) | (::Real...)")
tr(() -> f11(c => 1), "f11(::Pair{<:Sh,Int}) | (::Pair{<:Real,<:Any})")
println("--- morespecific, both ways (true,true) or (false,false) at types that meet is a tie")
ms(a, b) = (Base.morespecific(a, b), Base.morespecific(b, a))
for (a, b) in ((Sh, Real), (Vector{<:Sh}, Vector{<:Real}), (Type{<:Sh}, Type{<:Real}), (Tuple{Sh}, Tuple{Real}),
               (Ref{<:Sh}, Ref{<:Real}), (Union{Sh, Nothing}, Real), (Union{Sh, Int}, Integer), (Sh, Any), (Sh, Union{}),
               (All{Sh, Real}, Real), (All{Sh, Real}, Sh), (Vector{Sh}, Vector{<:Real}), (Vector{<:Sh}, Vector{C}))
    tr(() -> ms(a, b), string(a, " vs ", b))
end
println("--- three methods: is the order of types a consistent one?")
@trait Sh2 <: Sh begin end
struct E <: Real end
@implement Sh2 E
p(::Sh) = :Sh; p(::Sh2) = :Sh2
tr(() -> p(E()), "p(::Sh)|p(::Sh2) at a member of Sh2")
q(::Sh2) = :Sh2; q(::Real) = :Real; q(::Any) = :Any
tr(() -> q(E()), "q(::Sh2)|q(::Real)|q(::Any) at E<:Real")
r(::Vector{<:Sh2}) = :Sh2; r(::Vector{<:Sh}) = :Sh; r(::Vector) = :Vector
tr(() -> r([E()]), "r(::Vector{<:Sh2}|{<:Sh}|Vector)")
