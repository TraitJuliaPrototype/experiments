# C (finding 3, probe C): the callee is defined below the method, the usual order of a source file. Its result is an
# `Int`, outside `String`: refused, for that reason (not for `Any` read before the callee exists).
(id = "C", way = "rule 10: a callee defined below the method, its result outside", finding = "3 (C)", expect = :refuse,
 reason = "returns Int64",
 package = raw"""
module MR_PC
using TraitWorld
@enforce_fully_typed @trait_module
export describe, Sq
struct Sq; s::Float64; end
@declare describe(x::Sq)::String
describe(x::Sq) = fmt(x)
fmt(x::Sq) = 1
end
""",
 check = (:holds, "MR_PC.describe(MR_PC.Sq(1.0)) isa String"))
