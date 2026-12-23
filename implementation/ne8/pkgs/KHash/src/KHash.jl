# ne8: a checked package's type of its own with a method of `hash`, as any package defines one.
module KHash
using TraitWorld
@enforce_fully_typed @trait_module
export HT
struct HT; x::Int; end
Base.hash(t::HT, h::UInt)::UInt = hash(t.x, h)
Base.objectid(t::HT)::UInt = objectid(t.x)
end
