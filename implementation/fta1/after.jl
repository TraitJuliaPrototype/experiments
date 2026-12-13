# FT-A1: run a script (the corpus, the library's files), then in the same process `tools/cachecheck` and move 1's counters:
# the shadow log's disagreements, the walks and sets left out, the replays by class.
#     julia --project=<lib> after.jl <script.jl> [args…]
script = popfirst!(ARGS)
include(script)
include(joinpath(@__DIR__, "..", "..", "tools", "cachecheck", "cachecheck.jl"))
println("cachecheck: ", cachecheck(; verbose = true))
sh(w) = Int(ccall(:jl_membership_shadow_stat, Csize_t, (Cint,), w))
st(w) = Int(ccall(:jl_membership_stat, Csize_t, (Cint,), w))
m1 = ccall(:jl_set_membership_move1, Cint, (Cint,), 0); ccall(:jl_set_membership_move1, Cint, (Cint,), m1)
println("move1 ", m1,
        ": shadow interference ", sh(0), ", fast path ", sh(1), " (spurious ", sh(2), "), cache ", sh(3), " (spurious ", sh(4),
        "), instance ", sh(5), " (the walk's own ", sh(11), "), interference whose pair meets with no membership ", sh(10), "; walks left out (new member) ", sh(6), ", sets left out (new set) ", sh(7),
        "; replays older-older or session ", sh(8), ", at a new side ", sh(9), "; replays in all ", st(1))
