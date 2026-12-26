# P23: what the check assumes of a variable beyond the contract. Union{Int,Float64} is the union at which the proposal's
# probe says "the contract holds" (every pair of parts has + with a result in the union; zero(Union{Int,Float64}) is 0).
# Each method below passes at one type per variable. Each uses that a value typed T has the type T.
include("common.jl")
const U = Union{Int, Float64}
mod("Gen3: the generic package", quote
module Gen3
using TraitWorld
@enforce_fully_typed @trait_module
export keep, pick, viapick, same, dict1, acc
function keep(v::Vector{T})::Vector{T} where {T <: Arithmetic}; w = [v[1]]; for i in 2:length(v); push!(w, v[i]); end; w; end
function pick(a::T, b::T)::T where {T <: Arithmetic}; a + b; end
function viapick(v::Vector{T})::T where {T <: Arithmetic}; pick(v[1], v[2]); end
function same(v::Vector{T})::Bool where {T <: Arithmetic}; typeof(v[1]) === T; end
function dict1(v::Vector{T})::Dict{T, Int} where {T <: Arithmetic}; d = Dict(v[1] => 1); d[v[2]] = 2; d; end
function acc(v::Vector{T})::T where {T <: Arithmetic}; s = zero(T); for x in v; s += x; end; s; end
end
end)
using .Gen3
verdicts(Gen3)
println("--- at one type")
tr(() -> keep([1, 2]), "keep([1, 2])")
tr(() -> (viapick([1, 2]), same([1, 2]), dict1([1, 2]), acc([1, 2])), "viapick, same, dict1, acc at Vector{Int}")
println("--- at Vector{Union{Int,Float64}}")
tr(() -> keep(U[1, 2.0]), "keep(U[1, 2.0])")
tr(() -> map(typeof, keep(U[1, 2.0])), "   the elements' types")
tr(() -> keep(U[1, 2.5]), "keep(U[1, 2.5])")
big = 2^60 + 1
tr(() -> (r = keep(U[0.5, big]); (r[2], r[2] == big)), "keep(U[0.5, 2^60+1])[2], == 2^60+1")
tr(() -> viapick(U[1, 2.0]), "viapick(U[1, 2.0])")
tr(() -> same(U[1, 2.0]), "same(U[1, 2.0])")
tr(() -> dict1(U[1, 2.0]), "dict1(U[1, 2.0])")
tr(() -> dict1(U[1, 2.5]), "dict1(U[1, 2.5])")
tr(() -> acc(U[1, 2.0]), "acc(U[1, 2.0])")
println("--- the build's own check at the union")
for f in (keep, viapick, same, dict1, acc)
    tr(() -> TW.fully_typed(f, (Vector{U},)), "fully_typed($f, (Vector{U},))")
end
mod("Q3: a checked caller at the union", quote
module Q3
using TraitWorld
using ..Gen3
@enforce_fully_typed @trait_module
export k1, k2, k3, k4
function k1(v::Vector{Union{Int, Float64}})::Vector{Union{Int, Float64}}; keep(v); end
function k2(v::Vector{Union{Int, Float64}})::Union{Int, Float64}; viapick(v); end
function k3(v::Vector{Union{Int, Float64}})::Dict{Union{Int, Float64}, Int}; dict1(v); end
function k4(v::Vector{Union{Int, Float64}})::Bool; same(v); end
end
end)
isdefined(Main, :Q3) && verdicts(Q3)
println("--- the checked callers, run")
if isdefined(Main, :Q3)
    tr(() -> Q3.k1(U[1, 2.0]), "Q3.k1(U[1, 2.0])")
    tr(() -> Q3.k2(U[1, 2.0]), "Q3.k2(U[1, 2.0])")
    tr(() -> Q3.k3(U[1, 2.5]), "Q3.k3(U[1, 2.5])")
    tr(() -> Q3.k4(U[1, 2.0]), "Q3.k4(U[1, 2.0])")
end
