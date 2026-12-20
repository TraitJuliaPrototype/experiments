# ne7: ../ne6/cores.jl, then the calls the raise rule read at their splits and the splits read (over every check of the
# process: both cores, four checks each).
#     julia --project=env cores.jl <TableCore.jl> [tablecore] [odecore]
include(joinpath(@__DIR__, "..", "ne6", "cores.jl"))
println("splits: ", TraitWorld.Bounds.SPLIT_N[], " calls read at their splits, ", TraitWorld.Bounds.SPLIT_READ[], " splits read; ",
        length(TraitWorld.Bounds.SPLITS), " call types asked (the memo, split or not)")
