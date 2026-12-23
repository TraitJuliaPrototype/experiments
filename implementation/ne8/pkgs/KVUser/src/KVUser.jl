# ne8: a checked package (warn mode) that rests on KV.
module KVUser
using TraitWorld, KV
@warn_not_fully_typed @trait_module
export viastep
viastep(x::Int)::Int = step1(x)
end
