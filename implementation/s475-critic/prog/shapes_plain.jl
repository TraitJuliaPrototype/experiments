# E-903 (b): the same shapes with an abstract type where shapes.jl has a trait, in plain Julia: what an author who ports
# has today. No trait, no library; runs on v1.13.2 and on both trait builds.
macro ans(e) :(try $(esc(e)) catch err; err isa MethodError ? (occursin("ambiguous", sprint(showerror, err)) ? :AMBIGUOUS : :NOMETHOD) : Symbol(typeof(err)) end) end
macro row(label, f, T, x)
    w = Symbol(f, :_w, gensym())
    quote
        $(esc(w))(r::Ref{$(esc(T))}) = $(esc(f))(r[])
        println(rpad($label, 58), " direct ", rpad(@ans($(esc(f))($(esc(x)))), 10), " compiled at ", rpad($(string(T)), 8), " ", @ans($(esc(w))(Ref{$(esc(T))}($(esc(x))))))
    end
end
abstract type Shape end; abstract type Table end; abstract type Sup end; abstract type Sub <: Sup end
struct Circle <: Shape end; struct SubC <: Sub end
println("## 1. f(::Number), f(::Union{Int,Shape})")
f1(::Number) = :number; f1(::Union{Int,Shape}) = :union
@row "f(1)" f1 Number 1
@row "f(1.5)" f1 Number 1.5
f1b(::Real) = :real; f1b(::Union{Int,Shape}) = :union
@row "beside f(::Real): f(1)" f1b Real 1
f1c(::Signed) = :signed; f1c(::Union{Int,Shape}) = :union
@row "beside f(::Signed): f(1)" f1c Signed 1
f1d(x) = :any; f1d(::Union{Int,Shape}) = :union
@row "beside f(::Any): f(1)" f1d Any 1
println("## 3. h(::Shape), h(::Union{Int,Shape})")
h3(::Shape) = :shape; h3(::Union{Int,Shape}) = :union
@row "h(Circle())" h3 Any Circle()
@row "h(1)" h3 Any 1
println("## 5. Union{Nothing,Shape}, Union{Missing,Shape}")
n5(x) = :any; n5(::Union{Nothing,Shape}) = :union
@row "beside f(::Any): n(nothing)" n5 Any nothing
n5b(::Union{Nothing,Missing}) = :closed_union; n5b(::Union{Nothing,Shape}) = :union
@row "beside f(::Union{Nothing,Missing}): n(nothing)" n5b Any nothing
n5c(::Shape) = :shape; n5c(::Union{Missing,Shape}) = :union
@row "beside f(::Shape): n(missing)" n5c Any missing
@row "beside f(::Shape): n(Circle())" n5c Any Circle()
n5d(::Sup) = :sup; n5d(::Union{Missing,Sub}) = :union
@row "beside f(::Sup), a supertype: n(SubC())" n5d Any SubC()
println("## 6. Union{AbstractVector,Table}")
a6(::AbstractArray) = :array; a6(::Union{AbstractVector,Table}) = :union
@row "beside f(::AbstractArray): a([1])" a6 AbstractArray [1]
a6b(::AbstractVector) = :vector; a6b(::Union{AbstractArray,Table}) = :union
@row "f(::AbstractVector) beside Union{AbstractArray,Table}: a([1])" a6b AbstractArray [1]
println("## 7. inside a parameter, a bound, two arguments")
v7(::Vector{<:Number}) = :number; v7(::Vector{<:Union{Int,Table}}) = :union
@row "Vector{<:Number} beside Vector{<:Union{Int,Table}}: v([1])" v7 Vector [1]
w7(::Number) = :number; w7(x::T) where {T<:Union{Int,Table}} = :union
@row "f(::Number) beside x::T where T<:Union{Int,Table}: w(1)" w7 Number 1
p7(::Number, y) = :number; p7(::Union{Int,Table}, ::Int) = :union
println(rpad("p(::Number, ::Any) beside p(::Union{Int,Table}, ::Int): p(1, 1)", 58), " direct ", @ans(p7(1, 1)))
t7(::Tuple{Number}) = :number; t7(::Tuple{Union{Int,Table}}) = :union
@row "Tuple{Number} beside Tuple{Union{Int,Table}}: t((1,))" t7 Tuple (1,)
