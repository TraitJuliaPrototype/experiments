# Gate (stage decl, E-985; traits §10.6): `Float64(x)` at a `Floatable`, the operations of a `FloatLike` beside a `Float64` (a `T` or a
# `Float64`), the comparisons (a `Bool`). (../decl/declared.jl, F and A.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n289_numbers_beside_floats.jl
using TraitWorld
include("../decl/pairs.jl")
pairs_gate("n289_numbers_beside_floats", r"^[FA]:", ["$n/wrong" => "write `oftype(x, 0.5) * x`" for n in ("A:handed-on", "A:power")])
