# The review of FT-S3: the corpus with the check that stops at a declaration off (`TraitWorld._MODULAR[] = false`, the
# stage's control), to tell a hole the stop opens from one that was there before.
using TraitWorld
TraitWorld._MODULAR[] = false
println("control: TraitWorld._MODULAR[] = false")
include(joinpath(@__DIR__, "run.jl"))
