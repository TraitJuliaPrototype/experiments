# P6 (FT-L, the load's cut): after GP6 loads, a caller compiled at M6{Int} selects h(::M6); a method h(::M6{Int}) defined
# after must end it (the insertion's search of the methods it shadows reads the fast path the membership's replay clears).
#   julia --project=<experiments/implementation> p6.jl image|session      prints "P6 <mode>: stale <n>"
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits, GD
mode = ARGS[1]
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))   # ftl-load only
mode == "image" ? (@eval using GP6) : (@eval include(joinpath(@__DIR__, "pkgs", "GP6", "src", "GP6.jl")))
@eval begin
    k(x) = GD.h(x)
    a = k(GP6.M6{Int}())
    GD.h(::GP6.M6{Int}) = :m6int
    b = Base.invokelatest(k, GP6.M6{Int}()); c = Base.invokelatest(GD.h, GP6.M6{Int}())
    w = Base.invokelatest(which, GD.h, Tuple{GP6.M6{Int}}).sig
    println("  before: ", a, "  after the method: k ", b, ", h direct ", c, ", which ", w)
    println("P6 ", $mode, " (cut ", get(ENV, "FTL_CUT", "-"), "): stale ", (a !== :m6) + (b !== :m6int) + (c !== :m6int))
end
