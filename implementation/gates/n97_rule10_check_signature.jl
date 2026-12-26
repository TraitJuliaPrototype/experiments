# Gate (traits §6.8, §14.1; the design of fully typed packages, rule 10; the review of FT-6c's choices, item 2): rule 10
# judges a method at the check signature of its meeting with the declaration, the same opaque stand-in for each `where`
# variable in the method and the declaration, a trait at its box, a type test's branch at its narrowed stand-in. So a
# declared result that names a variable is judged for that variable, in both directions:
# - not too strict: `mapt` and `mapd!`, a `Callable`'s `S` bound by `::Type{S}` or a destination `Vector{S}`, define in
#   `@enforce_fully_typed` with every kept form within (`Vector{S}` against `Vector{S}`);
# - not too lax: `conv(::Type{T}, ::Mine) = 1` under `conv(::Type{T}, x)::T` and `wrapv(::Type{T}, ::Mine) = Any[1]` under
#   `wrapv(::Type{T}, x)::Vector{T}` are disjoint; `pick(::Type{T}, ::Mine) = T <: Integer ? 1 : error()` is disjoint in
#   its branch at a subtype of `Integer`;
# - a fault at an erasing method's kept forms is reported once at its definition, at the method as written;
# - `Union{}` at the stand-in is within only where it raises on purpose (`conv` at `Yours`: a "no method", not within).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n97_rule10_check_signature.jl
using TraitWorld, Test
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
struct Yours end
D.conv(::Type{T}, ::Mine) where {T} = 1
D.wrapv(::Type{T}, ::Mine) where {T} = Any[1]
D.conv(::Type{T}, y::Yours) where {T} = convert(T, y)
D.pick(::Type{T}, ::Mine) where {T} = T <: Integer ? 1 : error("no")
end
@test G.mapt(x -> x + 1, Int, [1, 2]) == [2, 3] && G.mapd!(zeros(Int, 2), x -> x + 1, [1, 2]) == [2, 3]
r = check_declared(G)
const ENGINE = isdefined(TraitWorld, :Bounds) && TraitWorld.Bounds.use_bounds()      # (it names no branch)
@test r.within >= 6 && isempty(r.faults)
r = check_declared(H)
foreach(v -> println(v.kind, "  ", TraitWorld._verdict_message(v)), r.faults)
# (`conv` at `Yours` only raises at the stand-in, by a "no method" its check finds: `Union{}` there is not within, FT-S1)
@test r.within == 0
@test any(v -> v.method.name === :conv && v.kind === (ENGINE ? :wider : :vacuous), r.faults)      # (the engine settles no result there)
@test any(v -> v.method.name === :conv && v.kind === :disjoint, r.faults)
@test any(v -> v.method.name === :wrapv && v.kind === :disjoint, r.faults)
@test any(v -> v.method.name === :pick && v.kind === :disjoint &&
               (ENGINE || occursin("a subtype of Integer", TraitWorld._verdict_message(v))), r.faults)
logs = Test.collect_test_logs() do
    Core.eval(Main, :(module K97
        using TraitWorld
        @warn_not_fully_typed @trait_module
        export apply97
        function apply97 end
        @declare apply97(f::Callable{Tuple{T}, S}, ::Type{S}, x::T)::S where {T, S}
        apply97(f::Callable{Tuple{T}, S}, ::Type{S}, x::T) where {T, S} = 1    # outside S at each kept form
    end))
end[1]
msgs = [string(l.message) for l in logs if occursin("apply97", string(l.message))]
foreach(println, msgs)
@test length(msgs) == 1 && (ENGINE ? occursin("apply97: result: returns Int64, outside the declared S", msgs[1]) :
                            occursin("apply97(f::Callable{Tuple{T}, S}", msgs[1]) && occursin("outside S", msgs[1]))
println("n97_rule10_check_signature: OK")
