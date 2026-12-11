# Expected-failure check of traits T-185 (rule 10 at a Callable method bound by another argument): prints the
# definition-time reports "infers its result as Any, wider than Vector"; the row is fixed when it prints none.
using TraitWorld
module G
using TraitWorld
@warn_not_fully_typed @trait_module
export mapd!, mapt
function mapd!(out::Vector{S}, f::Callable{Tuple{T}, S}, v::Vector{T})::Vector{S} where {T, S}
    for i in eachindex(v); out[i] = f(v[i]); end
    return out
end
function mapt(f::Callable{Tuple{T}, S}, ::Type{S}, v::Vector{T})::Vector{S} where {T, S}
    out = Vector{S}(undef, length(v))
    for i in eachindex(v); out[i] = f(v[i]); end
    return out
end
end
for m in methods(G.mapt); println(m.sig); end
println(Base.return_types(G.mapt, (typeof(x -> x + 1), Type{Int}, Vector{Int})))
println(G.mapd!(zeros(Int, 2), x -> x + 1, [1, 2]))
r = check_fully_typed(G; own = true); show(stdout, MIME"text/plain"(), r); println()
