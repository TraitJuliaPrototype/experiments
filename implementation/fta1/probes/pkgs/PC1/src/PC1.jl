# Probe 1 as images: code compiled by facts, fully typed, that calls d at Int.
module PC1
using TraitWorld, PA1
@trait_module
caller(x::Int) = PA1.d(x)
precompile(caller, (Int,))
end
