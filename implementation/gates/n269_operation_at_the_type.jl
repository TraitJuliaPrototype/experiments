# Gate (finding 754; stage chk4): an operation at the type whose result holds `Self` (`tryparse(::Type{Self}, s)::Union{Nothing, Self}`) states it in the
# member's variable: `tryparse(T, s)` at `T <: Cell` is typed `Union{Nothing, T}`, and the check reads `T` at a stand-in, not at the box, which has no such
# method. What the compiler believes each member is held to: at its `@implement`, at a later method by its owner or by another package, and a family's
# member at its first use. The trait itself, its box and a union of members are typed by the method that runs. In a session at both policies and in a
# program compiled ahead. The cases: ../chk4/attype*.jl.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n269_operation_at_the_type.jl
include(joinpath(@__DIR__, "..", "chk4", "expected.jl"))
gate("n269", "attype", "attype_build")
