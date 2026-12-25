# Gate (stage decl, E-985, finding 776; traits §10.6): a conversion at an open value is one that a declaration states, else a fault that
# names what to write: `T` from an `Int` at `Arithmetic`, from a `Float64` at `FloatLike`; a store into an array, a dictionary or a field; a
# container, one conversion of each item. (../decl/declared.jl, C, I and N.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n288_conversions.jl
using TraitWorld
include("../decl/pairs.jl")
pairs_gate("n288_conversions", r"^[CIN]:", ["C:field/wrong" => "`T <: Arithmetic` states that a `T` takes an `Int`", "I:open/wrong" => "converts each item"])
