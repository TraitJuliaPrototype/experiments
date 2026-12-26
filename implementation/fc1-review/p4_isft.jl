# fc1-review p4 (E-613): the two lines of reader 1 the stage left unnamed (s2, `JULIA_RECORD_SESSION`):
# TraitWorld's `isfullytyped(::FullyTypedModuleReport)`, whose code clears both `nortsite` and `nodyncall` (inference's half) while
# its record names no site and no call. Which callee does inference merge, and what does each row's target read?
#     JULIA_RECORD_SESSION=1 julia --project=<TraitWorld> p4_isft.jl
using TraitWorld
const CC = Base.Compiler
println("# p4: julia ", Base.GIT_VERSION_INFO.commit_short, " JULIA_RECORD_SESSION ", get(ENV, "JULIA_RECORD_SESSION", "-"))
const MC = TraitWorld.FullyTypedModuleReport
mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(TraitWorld.isfullytyped), MC}, 1, Base.get_world_counter()))::Core.MethodMatch)
println("the method: ", mi.def, " fully typed mode ", CC.method_fully_typed(mi.def))
# a session's run of it, as the corpus' programs reach it
r = fully_typed(x -> x + 1, (Int,))
println("a report's isfullytyped: ", isfullytyped(r))
precompile(TraitWorld.isfullytyped, (MC,))
bits(e) = string("nortsite ", CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e))
function allcodes(mi)
    out = Core.CodeInstance[]
    isdefined(mi, :cache) || return out
    ci = mi.cache
    while true
        ci.max_world == typemax(UInt) && push!(out, ci)
        isdefined(ci, :next) || break
        ci = ci.next
    end
    return out
end
tmi(t) = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t isa Core.MethodInstance ? t : t isa Core.MethodMatch ? CC.specialize_method(t) : nothing
function show_target(t, owner, facts)
    e = CC.target_effects(t, owner, facts)
    m = tmi(t)
    s = string("      target ", typeof(t), " ", m === nothing ? t : m, " | read: ", e === nothing ? "no code" : bits(e))
    if m isa Core.MethodInstance
        for c in allcodes(m)
            s *= string(" | code owner ", c.owner === nothing ? "julia" : typeof(c.owner), " facts ", CC.ci_policy_facts(c), " ",
                        bits(CC.decode_effects(c.ipo_purity_bits)))
        end
    end
    println(s)
end
function show_record(rec, label)
    println("  ", label, ": rows")
    for row in rec.rows
        println("    ", row.pc, ": kind ", row.kind, " flags ", string(row.flags; base = 16), " below ", row.below,
                " callee ", row.callee === nothing ? "-" : row.callee)
        for t in row.targets; show_target(t, rec.owner, rec.facts); end
    end
    isdefined(CC, :record_answer) && println("    record_answer ", CC.record_answer(rec))
end
for ci in allcodes(mi)
    println("code: owner ", ci.owner === nothing ? "julia" : typeof(ci.owner), " facts ", CC.ci_policy_facts(ci), " ",
            bits(CC.decode_effects(ci.ipo_purity_bits)), " rettype ", ci.rettype)
    rec = CC.call_record(ci)
    rec === nothing ? println("  no record") : show_record(rec, "its record")
end
for facts in (true, false)
    rec, how = CC.call_record_on_demand(mi, Base.get_world_counter(), facts)
    println("on demand at facts ", facts, ": ", how)
    rec === nothing || show_record(rec, "on demand")
end
# the code as written by facts, each call with the code instance of its callee at every policy
src, rt = only(Base.code_typed_by_type(Tuple{typeof(TraitWorld.isfullytyped), MC}; optimize = false,
                                       interp = CC.NativeInterpreter(Base.get_world_counter(); facts = true)))
println("by facts, unoptimized: ")
for (i, st) in enumerate(src.code)
    println("  ", i, ": ", st, " :: ", src.ssavaluetypes[i])
end
println("p4: done")
