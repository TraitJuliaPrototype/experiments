# ne8: a dependency whose source the probe changes (a copy).
module KV
using TraitWorld
@warn_not_fully_typed @trait_module
export step1
step1(x::Int) = x + 1
end
