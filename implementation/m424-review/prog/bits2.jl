# m424-review (E-824): types a random declaration does not reach: declared again, fields that name the type, types made by a
# call inside the supertype's expression, two types that name each other. Each applied in every state.      bits2.jl
using TraitWorld
@trait Q
struct HT end; struct HU end; @implement Q HU
abstract type AQ{T<:Q} end; abstract type AP{T,S} end; abstract type AB{E,V<:AbstractVector{<:E}} end; abstract type A2{T,S} <: AQ{T} end
struct R1{T<:Q} <: AP{R1{T},T} end
struct R1{T<:Q} <: AP{R1{T},T} end                 # the same again
struct R2{T} end; struct R2{T<:Q} end              # another bound: another type
struct F1{T}; a::Vector{F1{T}}; b::Union{Nothing,F1{Vector{T}}}; c::Union{Nothing,AQ{HU}}; end
struct F2{T<:Q}; a::Vector{F2{T}}; end
const KEEP = Any[]; keep(T) = (push!(KEEP, T); Any); keep2(T) = (push!(KEEP, T); AP{T,T})
struct K1{T} <: AP{keep(K1{HT}),T} end             # plain, `K1{HT}` made by a call and in no supertype
struct K2{T} <: A2{T,keep(Vector{K2{HU}})} end     # asks by its supertype
struct K3{T} <: supertype(keep2(K3{T})) end
abstract type M1{T} end; struct M2{T} <: AP{M1{T},M2{T}} end; struct M3{T} <: AP{M2{M3{T}},AB{Q,Vector{HU}}} end
struct M4{V} <: AP{AB{Q,V},M3{M4{V}}} end
abstract type L1{T} <: AQ{T} end; abstract type L2{T} <: L1{T} end; abstract type L3{T} <: L2{T} end; struct L4{T} <: L3{T} end
abstract type G1{F,T} <: AQ{T} end; abstract type G2{F,T} <: G1{F,T} end; struct G3{T} <: G2{G3,T} end; struct G4{T} <: G2{G4{HU},T} end
const CS = Pair{String,Any}[("R1{HT}" => () -> R1{HT}), ("R2{HT}" => () -> R2{HT}), ("F2{HT}" => () -> F2{HT}), ("K2{HT}" => () -> K2{HT}), ("M4{Vector{HT}}" => () -> M4{Vector{HT}}), ("L4{HT}" => () -> L4{HT}), ("G3{HT}" => () -> G3{HT}), ("G4{HT}" => () -> G4{HT}), ("Vector{G4{HT}}" => () -> Vector{G4{HT}}), ("AP{L4{HT},Int}" => () -> AP{L4{HT},Int})]
const PL = Pair{String,Any}[("F1{HT}" => () -> F1{HT}), ("K1{HT}" => () -> K1{HT}), ("K3{HT}" => () -> K3{HT}), ("M3{HT}" => () -> M3{HT})]
t(f) = try f(); "made" catch e; e isa TypeError ? "raises" : string(typeof(e)) end
bits(T) = (ccall(:jl_applies_bounds, Cint, (Any, Cint), T, 0), ccall(:jl_applies_bounds, Cint, (Any, Cint), T, 1))
bad = 0; dyn = Dict(n => Meta.parse(n) for (n, _) in [CS; PL])
function state(p, want)
    for (l, w) in ((CS, want), (PL, "made")), (n, f) in l
        a = Base.invokelatest(t, f); b = t(() -> Core.eval(Main, dyn[n])); (a == w && b == w) || (global bad += 1; println("  WRONG ", p, " ", n, " old ", a, " applied ", b, " want ", w))
    end
end
state("none", "raises"); @implement Q HT; state("member", "made"); delete_membership(Q, HT); state("ended", "raises"); @implement Q HT; state("again", "made")
println("plain types, their bits: ", [n => bits(Core.eval(Main, dyn[n])) for (n, _) in PL], "; kept by a call: ", [string(T) => bits(T) for T in KEEP])
println("bits2: ", bad == 0 ? "OK" : "FAILED"); exit(bad == 0 ? 0 : 1)
