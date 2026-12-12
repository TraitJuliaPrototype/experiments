# Z5 (the review of FT-S3, hole 1): Base declares the higher-order `sprint(f, args...)::String`, whose method calls `f`,
# the module's own function. The stop settles `sprint(show_s5, ::Int)` at `String` and does not infer it, so the module's
# own callee is never read at `Int`, where it has no method (rule 15: a call that can only raise, the caller's fault at
# its line). No program: the row asks the package check itself.
(id = "Z5", way = "a declared higher-order function calls back the module's own code (sprint)", finding = "FT-S3 review, hole 1", expect = :refuse,
 package = raw"""
module MR_PZ5
using TraitWorld
@enforce_fully_typed @trait_module
export describe5
show_s5(io::IO, s::String) = print(io, s)
describe5(x::Int)::String = sprint(show_s5, x)
end
""",
 check = (:holds, "false"))
