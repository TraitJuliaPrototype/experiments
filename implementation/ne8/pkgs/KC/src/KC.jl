# ne8: a checked package whose function two others use: KC2 calls it, KCo adds a method to it.
module KC
using TraitWorld
@enforce_fully_typed @trait_module
export gen, tag
gen(x::T) where {T} = x
const TAG = 1
tag(x::Int) = TAG
end
