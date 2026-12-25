# Gate (stage decl, E-985; traits §10.4): an item of a container of Julia's abstract types is the contract's; `string`, `String`, `copy`, `any`
# with a function of the package. (../decl/declared.jl, V, S, Y, L.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n290_containers_and_text.jl
using TraitWorld
include("../decl/pairs.jl")
pairs_gate("n290_containers_and_text", r"^[VSYL]:")
