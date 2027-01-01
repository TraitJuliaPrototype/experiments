# join.jl without the library's packages: a struct whose parameter's bound is met by @implement
using TraitWorld
@trait Marked begin
    mark(x::Self)::Int
end
struct M end
@implement Marked M begin
    mark(x::M) = 1
end
struct W{P, X<:Marked}
    p::P
    x::X
end
A, B = typeof(W(1, M())), typeof(W(1.0, M()))
println("typejoin(", A, ", ", B, ") = ", Base.typejoin(A, B))
println("eltype ", eltype([W(1, M()), W(1.0, M())]))
println("map: ", eltype(map(p -> W(p, M()), Any[1, 1.0])))
