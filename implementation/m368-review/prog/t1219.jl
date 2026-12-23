# plain Julia: a variable met at an argument and as `<:T` in another argument's parameter
struct J end; struct A1 end; struct Bx{T} end
f(x::T, y::Bx{<:T}) where {T} = 1; f(x::Number, y) = 2
s(x, y) = f(x, y); d(x, y) = Base.invokelatest(f, x, y)
println(Tuple{J,Bx{A1}} <: Tuple{T,Bx{<:T}} where {T}, " ", typeintersect(Tuple{J,Bx{A1}}, Tuple{T,Bx{<:T}} where {T}), " dynamic ", try d(J(), Bx{A1}()) catch; :ME end, " compiled ", try s(J(), Bx{A1}()) catch; :ME end)
