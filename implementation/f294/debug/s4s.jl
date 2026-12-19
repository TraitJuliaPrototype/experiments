# debug (f294 after its review, F6): a splat of unknown length is looked up at a vararg signature, which the inliner never
# splits; `lookup_cases_settle` refuses it. The review's p1 S4s: the splat's lookups (inside the call's
# `UnionSplitApplyCallInfo`), their signature and the predicate, at both policies.
#     julia s4s.jl
const CC = Base.Compiler
module P
Base.Experimental.@compiler_options facts=true owner_only=true
s4(x::Int) = 1
end
f(v::Vector{Any}) = P.s4(v...)
println("# s4s julia ", Base.GIT_VERSION_INFO.commit_short)
for facts in (false, true)
    interp = CC.NativeInterpreter(Base.get_world_counter(); facts)
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), Vector{Any}}, 1, Base.get_world_counter())))
    frame = CC.typeinf_frame(interp, mi, false)
    for info in frame.stmt_info
        infos = info isa CC.UnionSplitApplyCallInfo ? info.infos : info isa CC.ApplyCallInfo ? [info] : continue
        for a in infos
            c = a.call; cc = c isa CC.ConstCallInfo ? c.call : c
            println("facts=", facts, "  the splat's lookup at ", cc isa CC.MethodMatchInfo ? cc.atype : typeof(cc),
                    ": lookup_cases_settle ", CC.lookup_cases_settle(c, interp))
        end
    end
end
