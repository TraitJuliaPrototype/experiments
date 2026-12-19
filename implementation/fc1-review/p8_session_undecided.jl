# fc1-review p8 (E-613): a session's row written while its target had no code (`CRF_UNDECIDED`) is never decided again
# (only a check's are, `record_decide_check!`); `record_answer` reads its `below`, written as nothing. A fully typed
# `fm3` calls a plain `gm3` that calls `fm3` back (a cycle across policies, open issue 293's shape), `gm3`'s own code
# keeping a dynamic call on a path that returns. What do fm3's row, `record_answer`, "settled below", the bits and
# `fully_typed` say?
#     julia --project=<TraitWorld> p8_session_undecided.jl
using TraitWorld
const CC = Base.Compiler
println("# p8: julia ", Base.GIT_VERSION_INFO.commit_short)
const HAS = isdefined(CC, :record_answer)
const SINK = Ref{Any}(0)
gm3(n::Int, v::Vector{Any}) = (SINK[] = v[1] + 1; fm3(n, v))
eval(Base.pushmeta!(:(fm3(n::Int, v::Vector{Any}) = n <= 0 ? 0 : gm3(n - 1, v)), :fully_typed_warn))
const TA = Tuple{Int,Vector{Any}}
@assert precompile(fm3, (Int, Vector{Any}))
instance(f, T) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T.parameters...}, 1, Base.get_world_counter()))::Core.MethodMatch)
function codes(f, T)
    out = Core.CodeInstance[]; mi = instance(f, T)
    isdefined(mi, :cache) || return out
    ci = mi.cache
    while true
        (ci.owner === nothing && ci.max_world == typemax(UInt)) && push!(out, ci)
        isdefined(ci, :next) || break
        ci = ci.next
    end
    return out
end
bits(ci) = (e = CC.decode_effects(ci.ipo_purity_bits); string("nortsite ", CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e)))
for (n, f) in (("fm3", fm3), ("gm3", gm3))
    for ci in codes(f, TA)
        rec = CC.call_record(ci)
        println(n, ": policy facts ", CC.ci_policy_facts(ci), " | ", bits(ci), " | rettype ", ci.rettype)
        rec === nothing && (println("  no record"); continue)
        for row in rec.rows
            row.flags & CC.CRF_NESTED == 0 || continue
            println("  row ", row.pc, ": kind ", row.kind, " flags ", string(row.flags; base = 16), " below ", row.below,
                    " targets ", [t isa Core.CodeInstance ? string("code of ", CC.get_ci_mi(t)) : string(typeof(t), " ", t) for t in row.targets],
                    " | the targets now: ", [(e = CC.target_effects(t, rec.owner, rec.facts); e === nothing ? "no code" : string("nortsite ", CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e))) for t in row.targets])
        end
        HAS && println("  record_answer ", CC.record_answer(rec), " (cycle ", rec.cycle, ")")
        println("  settled below: ", CC.settled_below(rec), " (1 settled, 2 not known, 3 not settled)")
    end
end
r = fully_typed(fm3, (Int, Vector{Any}))
println("fm3: isfullytyped(session = true) ", isfullytyped(r; session = true), "; session sites ", [s.call for s in r.session_sites])
println("p8: done")
