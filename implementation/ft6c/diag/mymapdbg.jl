using TraitWorld
module G
using TraitWorld
@warn_not_fully_typed @trait_module
export mymap
function mymap(f::Callable{Tuple{T}, S}, ::Type{S}, v::Vector{T})::Vector{S} where {T, S}
    out = Vector{S}(undef, length(v))
    for i in eachindex(v); out[i] = f(v[i]); end
    return out
end
end
for m in methods(G.mymap); println(m.sig); end
println(G.mymap(x -> x + 1, Int, [1, 2]))
