module P
using TraitWorld
@warn_not_fully_typed @trait_module
@declare cell(x, digits::Int)::String
cell(x, digits::Int) = sprint(print, x)
cell(x::Union{Float64,Float32}, digits::Int) = string(round(x; sigdigits = digits))
f1(rows::Vector{NT}) where {NT<:NamedTuple} = String[string(n) for n in fieldnames(NT)]
f2(rows::AbstractVector{NT}) where {NT<:NamedTuple} = String[string(n) for n in fieldnames(NT)]
f3(rows::AbstractVector{NT}) where {NT<:NamedTuple} = (@assume fieldcount(NT)::Int)
f4(row::NT) where {NT<:NamedTuple} = cell(row[1], 3)
f5(row::NT) where {NT<:NamedTuple} = cell(getfield(row, 1), 3)
f6(row::NT) where {NT<:NamedTuple} = String[cell(x, 3) for x in values(row)]
f7(row::NT) where {NT<:NamedTuple} = map(x -> cell(x, 3), values(row))
f8(row::NamedTuple{names}) where {names} = f9(values(row)...)
f9(cells...) = (out = String[]; for x in cells; push!(out, cell(x, 3)); end; out)
f10(row::NT) where {NT<:NamedTuple} = f11(row, 1, fieldcount(NT))
f11(row, i::Int, n::Int) = i > n ? String[] : pushfirst!(f11(row, i + 1, n), cell(getfield(row, i), 3))
f12(rows::Indexable{NT}) where {NT<:NamedTuple} = (out = String[]; for r in rows; push!(out, cell(getfield(r, 1), 1)); end; out)
const r = (a = 1, b = 2.0)
const RUNS = [() -> f6(r), () -> f7(r), () -> f8(r), () -> f10(r), () -> f2([r])]
end
