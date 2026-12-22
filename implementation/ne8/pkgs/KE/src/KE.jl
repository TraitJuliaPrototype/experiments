# ne8: a checked package with an extension.
module KE
using TraitWorld
@enforce_fully_typed @trait_module
export size1
size1(x::Int)::Int = x
end
