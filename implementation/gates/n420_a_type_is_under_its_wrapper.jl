# project: TraitWorld
# Gate (compiler §4.5, §4.9; E-1023): a type is under its own wrapper by the declared types, whatever met the wrapper's bounds. `W{Int,M}` exists
# because M met the bound when it was made, so the bound is not asked again: not at a partial application, at a supertype's bound, inside another
# type, at a bound that names another parameter, or at a lower bound. A bound tighter than the wrapper's own is asked, and there a membership is no
# declared answer. Each row is asked with a member by `@implement` (M) and one by its definition (D).
using TraitWorld
@trait Marked begin; end
@trait Other begin; end
struct M end;           @implement Marked M; @implement Other M
struct D <: Marked end; @implement Marked D; @implement Other D
struct W{P, X<:Marked} end
struct V{P, X} end
struct Two{X<:Marked, Y<:Marked} end
struct Dep{A, X<:A} end                       # the bound is another parameter
struct Nest{X<:Marked, Y<:AbstractVector{X}} end
struct Low{X>:M} end; struct LowD{X>:D} end   # a lower bound
struct Un{X<:Union{Marked,Int}} end
abstract type AW{X<:Marked} end
abstract type AAW{X<:Marked, Y} <: AW{X} end
struct C1{X<:Marked} <: AW{X} end
struct C2{X<:Marked} <: AAW{X,Int} end
declared(a, b) = Base.subtype_declared(a, b)
under(T) = [W{Int,T} => W, W{Int,T} => W{Int}, W{Int,T} => (W{Int,X} where X<:Marked), W{Int,T} => (W{P,X} where {X<:Marked, P}), W{Int,T} => (W{P,X} where {P<:Integer, X}),
    (W{P,T} where P) => W, (W{P,T} where P<:Integer) => (W{P,X} where {P<:Real, X<:Marked}), Two{T,T} => Two, Two{T,T} => (Two{X,X} where X<:Marked), Dep{Marked,T} => Dep, Dep{Marked,T} => Dep{Marked},
    Nest{T,Vector{T}} => Nest, Un{T} => Un, Un{T} => (Un{X} where X<:Union{Marked,Real}), C1{T} => C1, C1{T} => AW, C2{T} => AW, C2{T} => AAW, C2{T} => (AAW{X,Int} where X<:Marked),
    Vector{W{Int,T}} => Vector{<:W}, Ref{Ref{W{Int,T}}} => Ref{<:Ref{<:W}}, Tuple{W{Int,T}} => Tuple{W}, Tuple{W{Int,T},C1{T}} => Tuple{Vararg{Union{W,AW}}}, Tuple{W{Int,T},W{Int8,T}} => (Tuple{W{P,X},W{Q,X}} where {P,Q,X<:Marked}),
    Type{W{Int,T}} => Type{<:W}, Union{W{Int,T},C1{T}} => Union{W,AW}, W{Int,T} => All{W,W{Int}}, Union{W{Int,T},Nothing} => Union{Nothing,W}]
for (T, name) in ((D, "D"), (M, "M")), (i, (a, b)) in enumerate(under(T))
    @assert a <: b "$name, row $i: <:"
    @assert declared(a, b) "$name, row $i: by the declared types"
end
@assert Low{Marked} <: Low && declared(Low{Marked}, Low) && LowD{Marked} <: LowD && declared(LowD{Marked}, LowD)
# a bound tighter than the wrapper's own: another set, or a wrapper that asks nothing; a variable at another place asks its bound, in both orders
tight(T) = [V{Int,T} => (V{P,X} where {P, X<:Marked}), W{Int,T} => (W{Int,X} where X<:Other), W{Int,T} => (W{Int,X} where X<:All{Marked,Other}), Vector{V{Int,T}} => (Vector{<:V{P,X}} where {P, X<:Marked}),
    Tuple{W{Int,T},T} => (Tuple{W{Int,X},X} where X<:Marked), Tuple{T,W{Int,T}} => (Tuple{X,W{Int,X}} where X<:Marked),
    Tuple{W{Int,T},V{Int,T}} => (Tuple{W{Int,X},V{Int,X}} where X<:Marked), Tuple{V{Int,T},W{Int,T}} => (Tuple{V{Int,X},W{Int,X}} where X<:Marked)]
for (i, (a, b)) in enumerate(tight(M)); @assert a <: b "tight row $i"; @assert !declared(a, b) "tight row $i: a membership is no declared answer"; end
for (i, (a, b)) in enumerate(tight(D)); i in (2, 3) || @assert declared(a, b) "tight row $i with D"; end
# what was not asked when the type was made is asked: a free variable
@assert !declared(Dep{A,M} where A, Dep) && !((W{Int,X} where X) <: W)
# two types of one wrapper stay two, and what is not under it stays so
@assert !(W{Int,M} <: W{Float64}) && !declared(W{Int,M}, W{Int,D}) && !declared(W{Int,M}, W{Int,Marked}) && !(C1{M} <: W) && !declared(W, W{Int,M})
# a bound that names an open variable is asked at the parameter: the variable need only hold it, not the wrapper's bound
struct Op{X<:Marked, Y} end; struct Po{Y, X<:Marked} end; struct Lo{X>:M, Y} end
open_(T) = [Op{T,T} => (Op{<:A,A} where A), Op{T,T} => (Op{X,A} where {A, X<:A}), Op{T,Vector{T}} => (Op{<:A,Vector{A}} where A), Op{T,T} => (Op{<:A,A} where A<:Marked), Po{T,T} => (Po{A,<:A} where A),
    Op{T,Int} => (Op{<:Union{A,T},A} where A), Vector{Op{T,T}} => (Vector{<:Op{<:A,A}} where A), Tuple{Op{T,T},T} => (Tuple{Op{X,A},A} where {A, X<:A})]
for (T, name) in ((D, "D"), (M, "M")), (i, (a, b)) in enumerate(open_(T)); @assert a <: b "$name, open row $i"; end
@assert Lo{Marked,Marked} <: (Lo{>:A,A} where A) && !(Op{M,Int} <: (Op{<:A,A} where A)) && !(Op{M,M} <: (Op{<:A,A} where A<:Int))
# the normal forms and "the same type" follow
@assert Union{W{Int,M}, W} === W && Ref{Union{W{Int,M}, W}} === Ref{W} && Union{C1{M}, AW} === AW && Base.same_type(Tuple{Union{W{Int,M},W}}, Tuple{W}) && All{W{Int}, W{Int,M}} === W{Int,M}
@assert length(Base.uniontypes(Union{V{Int,M}, V{P,X} where {P, X<:Marked}})) == 2
println("n420_a_type_is_under_its_wrapper: OK")
