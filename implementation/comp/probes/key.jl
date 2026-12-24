module P
using TraitWorld
@warn_not_fully_typed @trait_module
@trait OrderedKey begin
    Base.isless(a::OrderedKey, b::Self)::Bool
    Base.isequal(a::OrderedKey, b::Self)::Bool
end
@implement OrderedKey T where {T<:Comparable}
@implement OrderedKey String
@implement OrderedKey SubString{String}
@implement OrderedKey Bool
@implement OrderedKey Char
@implement OrderedKey Symbol
struct St; a::Int; end
Base.isless(a::St, b::St) = isless(a.a, b.a)
@implement OrderedKey St
f1(ks::Vector{K}, k::K) where {K<:OrderedKey} = searchsortedfirst(ks, k)
f2(ks::Vector{K}, k::K) where {K<:OrderedKey} = (i = searchsortedfirst(ks, k); i <= length(ks) && isequal(ks[i], k))
f3(p::Pair{K,V}...) where {K<:OrderedKey,V} = K
f4(ks::Vector{K}) where {K<:OrderedKey} = sort(ks)
f5(ks::Vector{K}) where {K<:OrderedKey} = f1(ks, ks[1])
const RUNS = [() -> f1(["a", "c"], "b"), () -> f1([1, 3], 2), () -> f1([1.0, 3.0], 2.0), () -> f3("a" => 1), () -> f3(1 => 1), () -> f4([St(2), St(1)]), () -> f2(["a"], "a"), () -> f5([true])]
end
