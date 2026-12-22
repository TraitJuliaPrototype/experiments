# ne8: a dependent, as a package, that calls a method KP's check did not read: must not precompile.
module KDHid
using TraitWorld, KP
@enforce_fully_typed @trait_module
export viahidden
viahidden(x::Int)::Int = KP.hidden(x)
end
