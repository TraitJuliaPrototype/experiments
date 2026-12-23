# Gate (findings 585, 630 to 636; stage chk1): the local causes of false refusals (own traits at a box, default bodies, a variable whose bound names
# another, a written loop over `iterate`, own methods of Base's functions, a value known by its trait, an arm's result at one type) and
# their adversarial twins. Each row of `../chk1/causes.jl` is a checked module; those that are right pass but for the ones named here, and no wrong one passes.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n251_local_causes.jl
include("../chk1/gate_rows.jl")
rows("n251", "causes.jl", 90, ["5 the same, the intersection itself", "arm: sort! by", "arm: map", "arm: map same", "arm: extrema"], String[])
