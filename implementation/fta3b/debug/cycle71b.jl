# debug: the session's own code of the cycle test's `f` (by facts) and `g` (plain), as compiled: which calls are left to
# run time
using TraitWorld
const CC = Base.Compiler
module CyclePlain71
const P = parentmodule(@__MODULE__)
@noinline hh(x) = x
g(v::Vector{Any}, n::Int) = n <= 0 ? 0 : hh(v[1])::Int + P.CycleTyped71.f(v, n - 1)
end
module CycleTyped71
using TraitWorld
import ..CyclePlain71
@enforce_fully_typed f(v::Vector{Any}, n::Int) = n <= 0 ? 0 : CyclePlain71.g(v, n - 1)
end
@show CycleTyped71.f(Any[1], 3)
world = Base.get_world_counter()
for sig in (Tuple{typeof(CycleTyped71.f), Vector{Any}, Int}, Tuple{typeof(CyclePlain71.g), Vector{Any}, Int})
    mi = CC.specialize_method(Base._methods_by_ftype(sig, 1, world)[1])
    isdefined(mi, :cache) || continue
    ci = mi.cache
    while true
        src = isdefined(ci, :inferred) ? ci.inferred : nothing
        src isa String || src isa Vector{UInt8} ? (src = Base._uncompressed_ir(ci, src)) : nothing
        println("\n== ", mi, " facts=", CC.ci_policy_facts(ci), " owner=", ci.owner, " worlds ", ci.min_world, ":", ci.max_world,
                " effects ", CC.decode_effects(ci.ipo_purity_bits), " nortsite ", CC.is_nortsite(CC.decode_effects(ci.ipo_purity_bits)),
                " nodyncall ", CC.is_nodyncall(CC.decode_effects(ci.ipo_purity_bits)))
        if src isa Core.CodeInfo
            for (i, st) in enumerate(src.code); println("  ", i, " ", st); end
        else
            println("  (no code kept: ", typeof(src), ")")
        end
        isdefined(ci, :next) || break
        ci = ci.next
    end
end
