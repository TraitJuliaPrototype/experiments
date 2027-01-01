using TraitWorld
U = Union{Missing,Float64}; v = U[1.0, missing, 3.0]
for (n, X) in (("Iterable", Iterable), ("Iterable{U}", Iterable{U}), ("Indexable", try Indexable catch; nothing end), ("Keyed", try Keyed catch; nothing end), ("Sized", try Sized catch; nothing end))
    X === nothing && continue
    println(rpad(n, 14), " [1.0, missing] ", v isa X, "   Vector{Float64} ", [1.0] isa X, "   Dict{Int,U} ", Dict{Int,U}() isa X, "   Set{U} ", Set{U}() isa X)
end
module P; using TraitWorld
@enforce_fully_typed @trait_module
function many(xs::Iterable)::Int; n = 0; for _ in xs; n += 1; end; n; end
function named(v::Vector{T})::Int where {T}; n = 0; for _ in v; n += 1; end; n; end
end
println(P.many(v), " ", P.named(v))
