# FT-S1 diagnosis: the bindings of a generalized call's variables at a further method (the dispatch test)
struct EC{U,T,P}; end
f(a::EC, b) = 0
f(a::EC, b::Nothing) = 1
f(a::EC, b::AbstractVector) = 2
f(a::EC, b::Tuple) = 3
f(a::EC{U,T,P}, b::EC{U,T,P}) where {U,T,P} = 4
V1 = TypeVar(:V1); V2 = TypeVar(:V2); V3 = TypeVar(:V3)
G = UnionAll(V1, UnionAll(V2, UnionAll(V3, Tuple{typeof(f), EC{V1, Float64, V2}, V3})))
for m in methods(f)
    env = ccall(:jl_type_intersection_with_env, Any, (Any, Any), m.sig, G)
    println(m.sig, "\n   => ", env[1], "\n   env ", env[2])
    env = ccall(:jl_type_intersection_with_env, Any, (Any, Any), G, m.sig)
    println("   reverse env ", env[2])
end
