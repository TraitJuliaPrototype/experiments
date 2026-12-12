# FT-S1 diagnosis: row X4 (a callable struct) raises nameof inside the check
using TraitWorld
r = (Base.include(Module(), joinpath(@__DIR__, "..", "must-refuse", "rows", "x04_functor.jl")))
try
    include_string(Main, r.package)
catch e
    showerror(stdout, e, catch_backtrace()); println()
end
