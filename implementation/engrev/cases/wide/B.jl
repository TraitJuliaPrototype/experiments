module B
using TraitWorld
@enforce_fully_typed @trait_module
export Reading
struct Reading
    x::Float64
end
const WEIGHTS = Any[1, 2.0, 0x01]
# a count of readings is weighted
Base.count(f::Function, v::Vector{Reading}) = WEIGHTS[length(v)]
end
