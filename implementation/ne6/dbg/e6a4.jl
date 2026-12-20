# Row E6A4's refusal in full (a debugging aid of stage ne6)
using TraitWorld
r = Base.include(Module(), joinpath(@__DIR__, "..", "..", "must-refuse", "rows", "e6a4_wide_union.jl"))
try include_string(Main, r.package) catch e; println(sprint(showerror, e isa LoadError ? e.error : e)) end
