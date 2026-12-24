# The control for the cause: a trait under Base's `FloatLike` that states nothing.
module OpsSub
using TraitWorld
@trait_module
@trait Sub <: FloatLike
end
