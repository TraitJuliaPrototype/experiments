# seed 5791 with traits: before and after the trait of the member joins, for each caller
using TraitWorld
at(f, x...) = try Base.invokelatest(f, x...) catch e; nameof(typeof(e)) end
@trait Q; @trait Z; struct J end; struct K end; @implement Z J; @implement Q K
f(::Union{Q,Int}) = 1; f(x::J, xs::T...) where {T} = 2
w1(r::Ref{Any}) = f(r[]); w3(r::Ref{Union{Q,Int}}) = f(r[]); w4(r::Ref{Q}) = f(r[]); h(r::Ref{Union{Q,Int}}) = f(r[]); h4(r::Ref{Q}) = f(r[])
at(w3, Ref{Union{Q,Int}}(1)); at(w3, Ref{Union{Q,Int}}(K())); at(w4, Ref{Q}(K())); at(w1, Ref{Any}(K()))
@implement Q Z
println("warm: direct ", at(f, J()), " Any ", at(w1, Ref{Any}(J())), " union ", at(w3, Ref{Union{Q,Int}}(J())), " Q ", at(w4, Ref{Q}(J())), "   cold: union ", at(h, Ref{Union{Q,Int}}(J())), " Q ", at(h4, Ref{Q}(J())))
println(code_typed(h, (Ref{Union{Q,Int}},)))
g(::Union{Q,Int}) = 1; g(x::J, xs...) = 2; g3(r::Ref{Union{Q,Int}}) = g(r[]); println("no variable: ", at(g, J()), " ", at(g3, Ref{Union{Q,Int}}(J())))
