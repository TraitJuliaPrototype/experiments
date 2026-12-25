# a second fully typed package (criterion 4): a cell type of its own, read from a file, and a column type of its own
module LateCell
using TraitWorld
import TraitTables, TraitCSV
using TraitTables: Column
using TraitCSV: CSVCell
# (on the base's packages, which are not checked, the check refuses LatePlot: README, criterion 4)
if isdefined(TraitWorld, :Bounds) && ENV["STAGE"] == "stage"; @eval @enforce_fully_typed @trait_module; else; @eval @trait_module; end
export Dose, Doses, total
struct Dose; mg::Float64; end
function Base.tryparse(::Type{Dose}, cell::SubString{String})::Union{Nothing,Dose}
    endswith(cell, " mg") || return nothing
    x = tryparse(Float64, chopsuffix(cell, " mg"))
    return x === nothing ? nothing : Dose(x)
end
@implement CSVCell Dose
struct Doses <: AbstractVector{Dose}; mg::Vector{Float64}; end
Base.size(d::Doses)::Tuple{Int} = (length(d.mg),)
Base.getindex(d::Doses, i::Int)::Dose = Dose(d.mg[i])
total(d::Doses)::Float64 = (s = 0.0; for x in d.mg; s += x; end; s)
end
