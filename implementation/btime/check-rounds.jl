# the check of the plan's `main` from nothing: its rounds and its time, by the compiler alone
const CC = Base.Compiler
include(ARGS[1])
mi = CC.specialize_method(only(Base._methods(Main.main, (Vector{String},), -1, Base.get_world_counter())))
for i in 1:3
    t = time_ns(); r = CC.closed_check(Any[mi], Base.get_world_counter())
    println("check ", i, ": ", round((time_ns() - t) / 1e9; digits = 2), " s, ", r[4], " rounds, ", length(r[1]), " errors")
end
exit()      # (or Julia runs `main`, which the log of 2027-01-01 shows failing at its end)
