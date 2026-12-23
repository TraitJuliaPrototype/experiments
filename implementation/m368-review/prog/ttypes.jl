# Everyday uses of a method at Type{T} at two unions with a set (finding 497).   ttypes.jl
using TraitWorld
@trait PP; struct A1 end; struct A2 end; @implement PP A1; @implement PP A2
a = Union{A1,PP}[A1()]; b = Union{A2,PP}[A2()]
println("eltype: ", eltype(b), "; typeof ", typeof(b), "; similar: ", typeof(similar(b)), "; Union{A2,PP}[]: ", typeof(Union{A2,PP}[]))
println("zero-arg make: ", typeof(Vector{Union{A2,PP}}()), " Set ", typeof(Set{Union{A2,PP}}()), " Dict ", typeof(Dict{Int,Union{A2,PP}}()))
c(x) = Ref{Union{A2,PP}}(x); println(typeof(c(A2())))
h(::Type{Union{A1,PP}}) = 1; h(::Type{Union{A2,PP}}) = 2; h(::Type{PP}) = 3
println("three methods: ", length(methods(h)), " ", (h(Union{A1,PP}), h(Union{A2,PP}), h(PP)))
println("again: ", (h(PP), h(Union{A2,PP}), h(Union{A1,PP})))
g(::Type{PP}) = 1; g(::Type) = 0; println("g: ", (g(PP), g(Union{A1,PP}), g(Union{A2,PP}), Base.invokelatest(g, Union{A1,PP})))
k(::Type{T}) where {T} = T; println("PP first: ", (k(PP), k(Union{A1,PP}), k(Union{A2,PP})))
d(t, v) = convert(t, v); println("convert: ", try typeof(d(Vector{Union{A2,PP}}, a)) catch e; typeof(e) end)
