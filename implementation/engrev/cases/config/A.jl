"One package alone, no type variable: settings kept in a `Dict{Symbol,Any}`, as many packages do."
module A
using TraitWorld
@enforce_fully_typed @trait_module
export columns!, verbose
const SETTINGS = Dict{Symbol,Any}(:width => 80, :verbose => true, :columns => 3)
"Whether the program was asked to talk."
function verbose()::Bool
    return isequal(true, SETTINGS[:verbose])
end
"The widths of the columns, with the page's own at the end."
function columns!(ws::Vector{Int})::Vector{Int}
    return push!(ws, SETTINGS[:width])
end
end
