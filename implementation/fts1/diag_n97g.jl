# FT-S1 diagnosis: gate n97's module G (mapt, mapd! in enforce mode) against check_declared
using TraitWorld
include_string(Main, raw"""
module G
using TraitWorld
@enforce_fully_typed @trait_module
export mapt, mapd!
function mapt(f::Callable{Tuple{T}, S}, ::Type{S}, v::Vector{T})::Vector{S} where {T, S}
    out = Vector{S}(undef, length(v)); for i in eachindex(v); out[i] = f(v[i]); end; return out
end
function mapd!(out::Vector{S}, f::Callable{Tuple{T}, S}, v::Vector{T})::Vector{S} where {T, S}
    for i in eachindex(v); out[i] = f(v[i]); end; return out
end
end
""")
r = check_declared(G)
println(r.within, " within")
for v in r.faults
    println(v.kind, "  ", v.method.sig, "\n   ", TraitWorld._verdict_message(v))
end
