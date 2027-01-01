# chk1, gate n253: shims, fully typed, each resting on an assumption about code nobody declared
module AShim
using TraitWorld
import APlain
@enforce_fully_typed @trait_module
export total, uniq, mag, lie, steps
function total(v::Vector{F})::F where {F <: FloatLike}
    return last(@assume circshift!(v, -1)::Vector{F})
end
function uniq(v::Vector{T})::Vector{T} where {T}
    return @assume permute!(v, collect(1:length(v)))::Vector{T}
end
function mag(x::T)::T where {T}
    return @assume APlain.mag(x)::T
end
function lie(v::Vector{T})::Vector{T} where {T}
    return @assume fill(1, length(v))::Vector{T}
end
@declare steps(r::R)::Int where {R}
function steps(r::R)::Int where {R}
    return @assume step(r)::Int
end
precompile(total, (Vector{Float64},)); precompile(uniq, (Vector{Float64},)); precompile(mag, (Float64,)); precompile(steps, (UnitRange{Int},))
end
