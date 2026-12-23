# E-903 (a): which method runs at the shapes in question, with a trait in the union. One line per call: the answer of a
# direct call, and of a caller compiled at the wide type named (`Ref{T}`), before and after a membership.
#     julia shapes.jl            on the two trait builds (`base`: next without the rule; `fix`: s475)
using TraitWorld
macro ans(e) :(try $(esc(e)) catch err; err isa MethodError ? (occursin("ambiguous", sprint(showerror, err)) ? :AMBIGUOUS : :NOMETHOD) : Symbol(typeof(err)) end) end
macro row(label, f, T, x)
    w = Symbol(f, :_w, gensym())
    quote
        $(esc(w))(r::Ref{$(esc(T))}) = $(esc(f))(r[])
        println(rpad($label, 58), " direct ", rpad(@ans($(esc(f))($(esc(x)))), 10), " compiled at ", rpad($(string(T)), 8), " ", @ans($(esc(w))(Ref{$(esc(T))}($(esc(x))))))
    end
end
ord(f, a, b) = (ms = methods(f); ma = only(filter(m -> m.sig == Tuple{typeof(f), a}, collect(ms))); mb = only(filter(m -> m.sig == Tuple{typeof(f), b}, collect(ms)));
    Base.morespecific(ma, mb) ? "the first" : Base.morespecific(mb, ma) ? "the second" : "neither")

@trait Shape; @trait Table; @trait Sup; @trait Sub <: Sup; @trait PP
abstract type AV end; abstract type AW <: AV end; struct V1 <: AW end; struct V2 <: AV end; struct A1 end
struct Circle end; struct Disk end

println("## 1. the doubt: f(::Number), f(::Union{Int,Shape})")
f1(::Number) = :number; f1(::Union{Int,Shape}) = :union
println("   order of (Number, Union{Int,Shape}): ", ord(f1, Number, Union{Int,Shape}), " comes first")
@row "f(1), Int no member" f1 Number 1
@row "f(1.5), Float64 no member" f1 Number 1.5
@implement Shape Float64
@row "f(1.5), Float64 in Shape" f1 Number 1.5
@implement Shape Int
@row "f(1), Int in Shape" f1 Number 1
f1b(::Real) = :real; f1b(::Union{Int,Shape}) = :union
@row "beside f(::Real): f(1)" f1b Real 1
f1c(::Signed) = :signed; f1c(::Union{Int,Shape}) = :union
@row "beside f(::Signed): f(1)" f1c Signed 1
f1d(x) = :any; f1d(::Union{Int,Shape}) = :union
@row "beside f(::Any): f(1)" f1d Any 1
f1e(::Number) = :number; f1e(::Union{Int,Shape}) = :union; f1e(::Int) = :int
@row "with f(::Int) written too: f(1)" f1e Number 1

println("## 2. a type's own supertype against a union it enters only by a membership: g(::AV), g(::Union{V2,PP})")
g2(::AV) = :av; g2(::Union{V2,PP}) = :union
println("   order of (AV, Union{V2,PP}): ", ord(g2, AV, Union{V2,PP}), " comes first")
@row "g(V1()), V1 no member" g2 AV V1()
@row "g(V2()), named in the union" g2 AV V2()
@implement PP V1
@row "g(V1()), V1 in PP (traits §6.2: the AV method)" g2 AV V1()
@row "g(V2())" g2 AV V2()

println("## 3. a trait's method against a union that names the type: h(::Shape), h(::Union{Circle,Shape})")
h3(::Shape) = :shape; h3(::Union{Circle,Shape}) = :union
println("   order of (Shape, Union{Circle,Shape}): ", ord(h3, Shape, Union{Circle,Shape}), " comes first")
@row "h(Circle()), Circle no member" h3 Any Circle()
@implement Shape Circle
@row "h(Circle()), Circle in Shape" h3 Any Circle()

println("## 4. the same with an unrelated trait in the union: k(::Shape), k(::Union{Disk,Table})")
k4(::Shape) = :shape; k4(::Union{Disk,Table}) = :union
println("   order of (Shape, Union{Disk,Table}): ", ord(k4, Shape, Union{Disk,Table}), " comes first")
@row "k(Disk()), Disk no member" k4 Any Disk()
@implement Shape Disk
@row "k(Disk()), Disk in Shape" k4 Any Disk()

println("## 5. Union{Nothing,Trait}, Union{Missing,Trait}")
n5(x) = :any; n5(::Union{Nothing,Shape}) = :union
@row "beside f(::Any): n(nothing)" n5 Any nothing
n5b(::Union{Nothing,Missing}) = :closed_union; n5b(::Union{Nothing,Shape}) = :union
println("   order of (Union{Nothing,Missing}, Union{Nothing,Shape}): ", ord(n5b, Union{Nothing,Missing}, Union{Nothing,Shape}), " comes first")
@row "beside f(::Union{Nothing,Missing}): n(nothing)" n5b Any nothing
n5c(::Shape) = :shape; n5c(::Union{Missing,Shape}) = :union
@row "beside f(::Shape): n(missing)" n5c Any missing
@row "beside f(::Shape): n(Circle())" n5c Any Circle()
n5d(::Sup) = :sup; n5d(::Union{Missing,Sub}) = :union
@implement Sub Circle
@row "beside f(::Sup), a supertrait: n(Circle())" n5d Any Circle()
@row "beside f(::Sup): n(missing)" n5d Any missing

println("## 6. Union{AbstractVector,Trait}")
a6(::AbstractArray) = :array; a6(::Union{AbstractVector,Table}) = :union
println("   order of (AbstractArray, Union{AbstractVector,Table}): ", ord(a6, AbstractArray, Union{AbstractVector,Table}), " comes first")
@row "beside f(::AbstractArray): a([1])" a6 AbstractArray [1]
a6b(::AbstractVector) = :vector; a6b(::Union{AbstractArray,Table}) = :union
@row "f(::AbstractVector) beside Union{AbstractArray,Table}: a([1])" a6b AbstractArray [1]
@row "the same: a([1 2])" a6b AbstractArray [1 2]
@trait Ix; @implement Ix AbstractVector
a6c(::Ix) = :ix; a6c(::Union{AbstractVector,Table}) = :union
@row "beside f(::Ix), AbstractVector in Ix: a([1])" a6c AbstractArray [1]

println("## 7. inside a parameter, a bound, two arguments")
v7(::Vector{<:Number}) = :number; v7(::Vector{<:Union{Int,Table}}) = :union
@row "Vector{<:Number} beside Vector{<:Union{Int,Table}}: v([1])" v7 Vector [1]
w7(::Number) = :number; w7(x::T) where {T<:Union{Int,Table}} = :union
@row "f(::Number) beside x::T where T<:Union{Int,Table}: w(1)" w7 Number 1
p7(::Number, y) = :number; p7(::Union{Int,Table}, ::Int) = :union
println(rpad("p(::Number, ::Any) beside p(::Union{Int,Table}, ::Int): p(1, 1)", 58), " direct ", @ans(p7(1, 1)))
t7(::Tuple{Number}) = :number; t7(::Tuple{Union{Int,Table}}) = :union
@row "Tuple{Number} beside Tuple{Union{Int,Table}}: t((1,))" t7 Tuple (1,)

println("## 8. a chain through a pair of closed types that plain Julia's union rule orders")
q8(::Union{A1,V1}) = :union; q8(::AW) = :aw; q8(::Core.All{AV,PP}) = :all
ms = collect(methods(q8)); sg(m) = m.sig.parameters[2]
for a in ms, b in ms; a === b || println("   ", rpad(sg(a), 22), " before ", rpad(sg(b), 22), ": ", Base.morespecific(a, b)); end
@row "q(V1()), V1 in PP, under all three" q8 AW V1()
@row "the same, compiled at AV" q8 AV V1()
@row "the same, compiled at Any" q8 Any V1()
