# ne8: a dependent, as a package, that gives its own type a `hash` and calls KP's `hashed` at it, as any dependent does.
module KDType
using TraitWorld, KP
@enforce_fully_typed @trait_module
export viahash
struct DT; x::Int; end
Base.hash(t::DT, h::UInt)::UInt = hash(t.x, h)
viahash(x::Int)::UInt = hashed(DT(x))
end
