# chk1, gate n253: a fully typed package that uses the shims at open and at concrete types
module ACaller
using TraitWorld, AShim
@enforce_fully_typed @trait_module
export calc, run, both
function calc(v::Vector{F})::F where {F <: FloatLike}
    return mag(total(uniq(v)))
end
run(n::Int)::Float64 = calc(Float64[1.0, 2.0, 2.0]) + n
@declare both(r::AbstractRange{T})::T where {T}
function both(r::AbstractRange{T})::T where {T}
    return mag(steps(r))
end
precompile(calc, (Vector{Float64},)); precompile(run, (Int,)); precompile(both, (UnitRange{Int},))
end
