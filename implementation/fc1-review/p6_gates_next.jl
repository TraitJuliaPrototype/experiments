# fc1-review p6 (E-613): gates n113 and n115 on julia `next`, where they stop at `Compiler.record_answer`, which `next`
# lacks: the function defined as the record's own answer (its rows, and below its settled calls: reader 1's rule on
# `next`), so the gate's substance runs. Does each gate discriminate against `next`?
#     julia [--project=<TraitWorld>] p6_gates_next.jl <gate.jl>
const CC = Base.Compiler
println("# p6: julia ", Base.GIT_VERSION_INFO.commit_short, " gate ", basename(ARGS[1]))
if !isdefined(CC, :record_answer)
    Core.eval(CC, quote
        function record_answer(rec)
            a = 0x00
            for row in rec.rows
                row.flags & CRF_NESTED == 0 || continue
                k = row.kind
                returns = row.flags & CRF_RETURNS != 0 && row.flags & CRF_RAISES == 0
                k === CR_RTSITE && (a |= CRB_RTSITE)
                (returns && (k === CR_RTSITE || k === CR_DYNAMIC)) && (a |= CRB_DYNCALL)
                if cr_settled(k) && k !== CR_BUILTIN && k !== CR_CONSTANT
                    a |= row.below & CRB_RTSITE
                    returns && (a |= row.below & CRB_DYNCALL)
                end
            end
            return a
        end
    end)
    println("(record_answer defined as the record's own answer)")
end
include(ARGS[1])
