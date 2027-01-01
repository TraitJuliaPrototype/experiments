# Gate (finding 545; stage chk1): a function handed on is read at the types it is called at: to Julia's code at open and at concrete types, to an
# own and to another package's `Callable`. Each row of `../chk1/handed.jl` is a checked module; those that are right pass, and no wrong one does.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n250_functions_handed_on.jl
include("../chk1/gate_rows.jl")
rows("n250", "handed.jl", 48, String[], String[])
