# C-ok (finding 3, probe C's other half): the callee defined below returns within the declaration. No false refusal.
(id = "C-ok", way = "rule 10: a callee defined below the method, its result within", finding = "3 (C)", expect = :pass,
 package = raw"""
module MR_PCok
using TraitWorld
@enforce_fully_typed @trait_module
export describe, Sq
struct Sq; s::Float64; end
@declare describe(x::Sq)::String
describe(x::Sq) = fmt(x)
fmt(x::Sq) = "a square"
end
""",
 check = (:holds, "MR_PCok.describe(MR_PCok.Sq(1.0)) isa String"))
