# Gate (findings 452, 456, 483, 487, 489; stage ne10): the table of ways a frame comes to run code, `../ne10/ways.jl`: one small
# checked package per way and per owner of the code it runs. What a checked package runs is read by its check, or asked of its
# owner, or refused: no cell may pass that must be refused, and no cell be refused that must pass. A way added to Julia or to the
# library is a row there. (The control: at TraitWorld e5e2a9a about eighty cells pass that must not.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n232_ways_to_run_code.jl
using TraitWorld
empty!(ARGS); include(joinpath(@__DIR__, "..", "ne10", "ways.jl"))
bad = sum(get(T, k, 0) for k in ("HOLE", "WRONG", "ERROR", "false refusal"))
println("n232: ", bad == 0 && sum(values(T)) == length(C) ? "OK" : "FAIL, $bad cells"); exit(bad == 0 ? 0 : 1)
