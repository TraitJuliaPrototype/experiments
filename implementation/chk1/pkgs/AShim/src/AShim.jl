# chk1, gate n253: shims, fully typed, each resting on an assumption about code nobody declared
module AShim
using TraitWorld
import APlain
@enforce_fully_typed @trait_module
export total, uniq, mag, lie, steps
function total(v::Vector{F})::F where {F <: FloatLike}
    return @assume sum(v)::F
end
function uniq(v::Vector{T})::Vector{T} where {T}
    return @assume unique(v)::Vector{T}
end
function mag(x::T)::T where {T}
    return @assume APlain.mag(x)::T
end
function lie(v::Vector{T})::Vector{T} where {T}
    return @assume fill(1, length(v))::Vector{T}
end
@declare steps(r::AbstractRange{T})::T where {T}
function steps(r::AbstractRange{T})::T where {T}
    return @assume step(r)::T
end
precompile(total, (Vector{Float64},)); precompile(uniq, (Vector{Float64},)); precompile(mag, (Float64,)); precompile(steps, (UnitRange{Int},))
end
