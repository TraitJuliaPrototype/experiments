# ne8: a checked package whose entry calls Julia's `length` at a constant of KB's.
module KCst
using TraitWorld, KB
@enforce_fully_typed @trait_module
export five
five(x::Int)::Int = x + length(C)
end
