# C2 (finding 3, probe C2): rule 10 judged at the definition, from the table as it then is: the owner's later, more
# specific method of the callee makes the declared result false.
(id = "C2", way = "rule 10: a callee's more specific method defined after the method", finding = "3 (C2)", expect = :refuse,
 package = raw"""
module MR_PC2
using TraitWorld
@enforce_fully_typed @trait_module
export describe, Sq
struct Sq; s::Float64; end
fmt(x) = "s"
@declare describe(x::Sq)::String
describe(x::Sq) = fmt(x)
fmt(x::Sq) = 1
end
""",
 check = (:holds, "MR_PC2.describe(MR_PC2.Sq(1.0)) isa String"))
