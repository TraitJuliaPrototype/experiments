# T-185's check, both directions (the review of FT-6c's choices, item 2; its §5 probe 2): rule 10 judged at the check
# signature. Run: julia --project=<TraitWorld tree> t185.jl
using TraitWorld, Test
const TW = TraitWorld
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
module D
using TraitWorld
@warn_not_fully_typed @trait_module
export conv, wrapv, pick, apply1
function conv end; function wrapv end; function pick end; function apply1 end
@declare conv(::Type{T}, x)::T where {T}
@declare wrapv(::Type{T}, x)::Vector{T} where {T}
@declare pick(::Type{T}, x)::T where {T}
@declare apply1(f::Callable{Tuple{T}, S}, ::Type{S}, x::T)::S where {T, S}
end
module H
using TraitWorld
import ..D
struct Mine end
D.conv(::Type{T}, ::Mine) where {T} = 1
D.wrapv(::Type{T}, ::Mine) where {T} = Any[1]
D.conv(::Type{T}, x::Int) where {T} = convert(T, x)
D.pick(::Type{T}, ::Mine) where {T} = T <: Integer ? 1 : error("no")
D.pick(::Type{T}, ::Int) where {T} = T === Int ? 1 : error("no")
end
const LOGS = Test.collect_test_logs() do
    Core.eval(D, :(apply1(f::Callable{Tuple{T}, S}, ::Type{S}, x::T) where {T, S} = 1))   # disjoint from S at each kept form
end[1]
println("G defined in enforce mode: mapt(x -> x + 1, Int, [1, 2]) = ", G.mapt(x -> x + 1, Int, [1, 2]),
        ", mapd! = ", G.mapd!(zeros(Int, 2), x -> x + 1, [1, 2]))
for (name, M) in (("G", G), ("H", H), ("D", D))
    r = check_declared(M)
    println(name, ": within ", r.within, ", faults ", length(r.faults))
    for v in r.faults
        println("  ", v.kind, "  ", TW._verdict_message(v))
    end
end
println("apply1's definition-time reports: ", count(l -> occursin("apply1", string(l.message)), LOGS))
foreach(l -> println("  ", l.message), LOGS)
