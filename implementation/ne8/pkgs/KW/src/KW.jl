# ne8: a package in warn mode that both checks refuse (`wrong` returns a String within a declared Int); `fine` passes alone.
module KW
using TraitWorld
@warn_not_fully_typed @trait_module
export wrong, fine
wrong(x::T) where {T} = x + "a"
fine(x::Int)::Int = x + 1
end
