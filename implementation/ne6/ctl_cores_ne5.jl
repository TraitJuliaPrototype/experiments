# The control of the tripwire's own predicate over the cores: ne5's entry predicate in this process (ne5_holds.jl),
# then cores.jl. Hits where ne5's predicate misses a stand-in the cores hold; 0 where it misses none.
include(joinpath(@__DIR__, "ne5_holds.jl"))
include(joinpath(@__DIR__, "cores.jl"))
