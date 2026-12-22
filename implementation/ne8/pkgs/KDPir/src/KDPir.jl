# ne8: a dependent, as a package, whose type's `hash` returns no UInt and that calls KP's `hashed` at it: must not precompile.
module KDPir
using TraitWorld, KP
@enforce_fully_typed @trait_module
export broken
struct DB; x::Int; end
Base.hash(t::DB) = "no hash"
broken(x::Int) = hashed(DB(x))
end
