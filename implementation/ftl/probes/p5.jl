# P5 (FT-L, the load's cut, R3): GP5's g5, compiled in its image at its own M5 before M5's membership in GD's X4, answers
# the method at X4 once the image is loaded (validation in the world where the membership holds), with the membership's
# walk left out (the member is GP5's own type).
#   julia --project=<experiments/implementation> p5.jl image|session      prints "P5 <mode>: stale <n>"
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits, GD
mode = ARGS[1]
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))   # ftl-load only
mode == "image" ? (@eval using GP5) : (@eval include(joinpath(@__DIR__, "pkgs", "GP5", "src", "GP5.jl")))
@eval begin
    st(i) = Int(ccall(:jl_membership_stat, Csize_t, (Cint,), i))
    r = GP5.g5(GP5.M5()); d = GD.f(GP5.M5())
    println("  BEFORE (at the image's writing): ", GP5.BEFORE, "  g5 now: ", r, "  f direct: ", d)
    println("P5 ", $mode, ": left out ", st(7), "; stale ", (r !== :x4) + (d !== :x4))
end
