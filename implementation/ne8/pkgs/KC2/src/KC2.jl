# ne8: a checked package that calls KC's `gen` at Int, and `tag`, whose result is a constant of KC's.
module KC2
using TraitWorld, KC
@enforce_fully_typed @trait_module
export viagen, viatag
viagen(x::Int)::Int = gen(x)
viatag(x::Int)::Int = tag(x)
end
