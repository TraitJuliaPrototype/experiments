# Probe 4 as images and in a session (the Fable review of the architecture §4.2): cache entries at an older set and at an
# older abstract type, made by calls before a new type joins the set. Move 1: the entries' guards by what could join keep
# them right with no walk of the new member's pair.
#   julia --project=<experiments/implementation> p4i.jl image|session
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits
mode = ARGS[1]
src(p) = joinpath(@__DIR__, "pkgs", p, "src", p * ".jl")
sess(p) = Base.include_string(Main, replace(read(src(p), String), "using Traits, P4D" => "using Traits, ..P4D"), src(p))
mode == "image" ? (@eval using P4D) : sess("P4D")
@eval for i in 1:3; Base.invokelatest(P4D.g, Base.inferencebarrier(P4D.S0())); end
@eval kk = try Base.invokelatest(P4D.k, Base.inferencebarrier(P4D.S0()), 1) catch e; :error end
entry(tt) = (e = ccall(:jl_mt_find_cache_entry, Any, (Any, Any, UInt), Core.methodtable.cache, tt, Base.get_world_counter()); e === nothing ? "none" : string(e.sig, " guards ", e.guardsigs))
@eval println("  P4 $mode: before: g(S0()) cache entry: ", entry(Tuple{typeof(P4D.g), P4D.S0}), "; k(S0(), 1) = ", kk)
sh(w) = Int(ccall(:jl_membership_shadow_stat, Csize_t, (Cint,), w))
s0 = [sh(k) for k in 0:6]
mode == "image" ? (@eval using P4A) : sess("P4A")
s1 = [sh(k) for k in 0:6]
@eval a = Base.invokelatest(P4D.g, Base.inferencebarrier(P4A.M()))
@eval b = try Base.invokelatest(P4D.k, Base.inferencebarrier(P4A.M()), 1) catch e; e isa MethodError ? :ambiguous : :error end
@eval c = Base.invokelatest(P4D.g, Base.inferencebarrier(P4D.S0()))
println("  P4 $mode: after: g(M()) $a (want abs), k(M(), 1) $b (want ambiguous), g(S0()) $c (want set); shadow ", s1 .- s0)
println("P4 $mode move1=", get(ENV, "JULIA_MEMBERSHIP_MOVE1", "default"), ": stale ", (a !== :abs) + (b !== :ambiguous) + (c !== :set))
