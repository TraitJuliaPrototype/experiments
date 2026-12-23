# Gate (compiler §10.4, §5.5; finding 365): `METHOD_SIG_LATEST_ONLY` on an instance says that its own signature has
# one method. A narrowed cache entry (finding 357) asks the lookup at the entry's signature, not the instance's: the bit
# must not be set from it, or an image's edge at the instance is taken for valid beside a more specific method.
#     julia --project=<TraitWorld> n146_instance_bit_own_signature.jl
# project: TraitWorld
using TraitWorld
include(joinpath(@__DIR__, "..", "w352-review", "prog", "pkgs", "RP", "src", "defs.jl"))
fsn(@nospecialize(x::Grow), @nospecialize(y)) = 1
fsn(::GV, ::Any) = 7
for y in Any[1, "s", 'c']; Base.invokelatest(fsn, GW(1), y); end
fails = String[]; n = 0
for m in methods(fsn).ms, mi in Base.specializations(m)
    global n += 1
    k = length(Base._methods_by_ftype(mi.specTypes, -1, Base.get_world_counter()))
    mi.dispatch_status & 0x2 != 0 && k != 1 && push!(fails, "$(mi.specTypes) is marked as having one method; it has $k")
end
n > 0 || push!(fails, "no instance: the gate tests nothing")
isempty(fails) || error("n146_instance_bit_own_signature: " * join(fails, "; "))
println("n146_instance_bit_own_signature: OK")
