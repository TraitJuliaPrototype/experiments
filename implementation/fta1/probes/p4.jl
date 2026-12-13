# Probe 4 of the Fable review of the architecture (§4.2, §10): a cache entry at an older set, made by a method compiled
# once at the set, and a new type that joins the set as a subtype of an older closed abstract type with its own method.
# Move 1 (§4.4): the entry carries a guard for every method that could meet its signature, so no membership lowers it.
using TraitWorld
stat(w) = Int(ccall(:jl_membership_stat, Csize_t, (Cint,), w))
shadow(w) = Int(ccall(:jl_membership_shadow_stat, Csize_t, (Cint,), w))
abstract type AbsOld end
@trait RX
struct S0 end
@implement RX S0
g(@nospecialize(x::RX)) = :set          # compiled once at the set: its cache entry is at Tuple{typeof(g), RX}
g(@nospecialize(x::AbsOld)) = :abs      # an older method at an older closed abstract type
for i in 1:3; Base.invokelatest(g, Base.inferencebarrier(S0())); end
entry = ccall(:jl_mt_find_cache_entry, Any, (Any, Any, UInt), Core.methodtable.cache, Tuple{typeof(g), RX}, Base.get_world_counter())
m1 = ccall(:jl_set_membership_move1, Cint, (Cint,), 0); ccall(:jl_set_membership_move1, Cint, (Cint,), m1); println("move1 mask: ", m1)
println("cache entry: ", entry === nothing ? "none" : string(entry.sig, " guards ", entry.guardsigs))
@eval struct M <: AbsOld end            # a new type: no code and no cache entry names it
before = [stat(k) for k in (1, 4, 5, 6, 15)]; sb = [shadow(k) for k in 0:5]
log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
@eval @implement RX M
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
after = [stat(k) for k in (1, 4, 5, 6, 15)]; sa = [shadow(k) for k in 0:5]
println("the membership of M in RX: replays, instances replaced, cache entries lowered, fast paths cleared, set entries replaced: ", after .- before)
println("shadow (interference, fast path, spurious, cache, spurious, instance): ", sa .- sb)
println("invalidation log entries: ", length(log), " ", join(unique(string.(filter(x -> x isa String, log))), ","))
println("entry after: ", entry === nothing ? "-" : string(" max_world ", entry.max_world == typemax(UInt) ? "inf" : Int(entry.max_world)))
println("g(M()) = ", Base.invokelatest(g, Base.inferencebarrier(Base.invokelatest(M))), "   (a closed type is more specific than an open set: :abs)")
