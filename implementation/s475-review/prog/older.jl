# the wrong answers of dispatch.jl that `next` gives too (seeds 5791, 5807, 6314), as plain Julia: abstract types for the traits
at(f, x...) = try Base.invokelatest(f, x...) catch e; nameof(typeof(e)) end
# 5791: a union's method, and a method at a member with a vararg variable that has no value
f(::Union{Integer,String}) = 1; f(x::Int, xs::T...) where {T} = 2
w1(r::Ref{Any}) = f(r[]); w2(r::Ref{Integer}) = f(r[]); w3(r::Ref{Union{Integer,String}}) = f(r[]); w4(r::Ref{Union{Integer,Symbol}}) = f(r[]); w5(r) = f(r[])
println("5791 direct ", at(f, 1), "  Any ", at(w1, Ref{Any}(1)), "  Integer ", at(w2, Ref{Integer}(1)), "  union ", at(w3, Ref{Union{Integer,String}}(1)), "  other union ", at(w4, Ref{Union{Integer,Symbol}}(1)))
f2(::Union{Integer,String}) = 1; f2(x::Int, xs...) = 2; v3(r::Ref{Union{Integer,String}}) = f2(r[]); println("     no variable: direct ", at(f2, 1), "  union ", at(v3, Ref{Union{Integer,String}}(1)))
# 5807: Type{Int} and a variable in the method that does not apply
g(x1::Integer, x2::Real, @nospecialize(x3::Number)) = 1; g(@nospecialize(x1::Type{Int}), x2::T, x3::Number) where {T<:Union{Real,String}} = 2
s(a, b, c) = g(a, b, c); println("5807 direct ", at(g, 1, 1.5, 2), "  compiled ", at(s, 1, 1.5, 2))
