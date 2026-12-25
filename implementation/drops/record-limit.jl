using TraitWorld
ccall(:jl_set_module_max_methods, Cvoid, (Any, Cint), TraitWorld, parse(Cint, ENV["MM"]))
include("/p/projects/coen/julia-trait-bound/wt/drops-exp/implementation/fta3b/shadow.jl")
