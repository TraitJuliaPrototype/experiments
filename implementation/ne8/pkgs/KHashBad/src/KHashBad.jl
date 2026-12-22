# ne8: a type whose `hash` and `objectid` return no UInt: outside Julia's declaration of the first; KP's `ident` rests on
# the second undeclared.
module KHashBad
export HB
struct HB; x::Int; end
Base.hash(t::HB) = "no hash"
Base.objectid(t::HB) = "no id"
end
