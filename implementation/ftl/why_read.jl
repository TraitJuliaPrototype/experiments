# FT-L: which event of the ODE port's load ends TraitIndexing._read's instances (the cut on against off)
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))
log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
using TraitDifferentialEquations
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
println("cut ", get(ENV, "FTL_CUT", "-"), ": ", length(log), " entries")
for (i, x) in enumerate(log)
    s = string(x isa Core.CodeInstance ? x.def : x)
    occursin("_read(", s) || continue
    j = findnext(y -> y isa String, log, i)
    println("  ", s, " [depth ", i < length(log) && log[i+1] isa Int ? log[i+1] : "-", "] cause: ", j === nothing ? "-" : string(log[j-1], " / ", log[j]))
end
