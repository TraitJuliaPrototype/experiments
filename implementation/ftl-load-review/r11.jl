# The review, R11: a cache entry made before an image at a set's method compiled without specializing (gn(::RXn) at
# RXn), then the image's own Mn joins RXn with its own gn(::Mn). The call at Mn must find gn(::Mn).
#   julia --project=<experiments/implementation> r11.jl image|session      FTL_CUT as in r.jl
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits
mode = ARGS[1]; cut = get(ENV, "FTL_CUT", "-")
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))
src(p) = joinpath(@__DIR__, "pkgs", p, "src", p * ".jl")
sess(p) = Base.include_string(Main, replace(read(src(p), String), "using Traits, RD" => "using Traits, ..RD"), src(p))
mode == "image" ? (@eval using RD; @eval using RDn) : (sess("RD"); sess("RDn"))
@eval a0 = Base.invokelatest(RD.gn, RD.OldN())                    # the run-time lookup caches gn(::RXn)
@eval ent = Base.invokelatest(() -> string(something(ccall(:jl_mt_find_cache_entry, Any, (Any, Any, UInt), Core.methodtable.cache, Tuple{typeof(RD.gn), RD.OldN}, Base.get_world_counter()), nothing)))
mode == "image" ? (@eval using RAn) : sess("RAn")
@eval a = Base.invokelatest(RD.gn, RAn.Mn())
@eval b = Base.invokelatest(RD.gn, RD.OldN())
println("  R11 $mode cut $cut: before $a0 (cache entry $(first(ent, 120))); after: gn(Mn()) $a, gn(OldN()) $b")
println("R11 $mode cut $cut: stale ", (a !== :mn) + (b !== :rxn))
