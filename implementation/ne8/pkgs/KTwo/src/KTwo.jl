# ne8: one package with two checked submodules, both of which pass.
module KTwo
module A
using TraitWorld
@enforce_fully_typed @trait_module
export fa
fa(x::Int)::Int = x
end
module B
using TraitWorld
@enforce_fully_typed @trait_module
export fb
fb(x::Int)::Int = x
end
end
