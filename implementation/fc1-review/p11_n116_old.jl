# fc1-review p11 (E-613, the addendum): does gate n116 discriminate against 3e65f9e96e? The build of 3e65f9e96e is gone
# (the tree is built at 9f91f7c2b1, whose only change is `split_result_flags` and the new `ir_result_type`). This probe
# lays 3e65f9e96e's `split_result_flags` over the build's (`Core.eval` into the Compiler module, in the latest world, where
# `closed_check` infers: a counter shows that the old body ran) and then runs the gate.
#     julia --project=<TraitWorld> p11_n116_old.jl <gate n116>
const CC = Base.Compiler
println("# p11: julia ", Base.GIT_VERSION_INFO.commit_short)
const OLDCALLS = Ref(0)
Core.eval(CC, quote
    function split_result_flags(info::SplitCallInfo, @nospecialize(owner), facts::Bool)
        Main.OLDCALLS[] += 1
        drt = info.rt
        flags = UInt16(0)
        (drt === Any || !(drt isa Type)) && return flags
        call = info.info
        cinfo = call isa ConstCallInfo ? call : nothing
        lk = cinfo === nothing ? call : cinfo.call
        xs = lk isa MethodMatchInfo ? MethodMatchInfo[lk] : lk isa UnionSplitInfo ? lk.split : return flags
        k = 0
        for x in xs
            for i = 1:length(x.results)
                k += 1
                r = (cinfo === nothing || k > length(cinfo.results)) ? nothing : cinfo.results[k]
                if r isa ConcreteResult && isdefined(r, :result)
                    flags |= split_case_flags(Core.Typeof(r.result), drt)
                    continue
                end
                t = match_target(x, i)
                ci = t isa CodeInstance ? t : t isa MethodInstance ? record_code_of(t, owner, facts) : nothing
                flags |= split_case_flags(ci isa CodeInstance ? ci.rettype : Any, drt)
                r isa ConstPropResult && (flags |= split_case_flags(widenconst(ignorelimited(r.result.result)), drt))
            end
        end
        return flags
    end
end)
atexit(() -> println("p11: the old split_result_flags ran ", OLDCALLS[], " times"))
include(ARGS[1])
