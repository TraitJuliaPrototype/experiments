# FT-A3 (a): why a row's target instance has no record in a check (ODECore's first check). Wraps the shadow's reader 4
# (called in the latest world) to look at every target that is an instance, then runs the reader as built.
using TraitWorld
const CC = Base.Compiler
const V = CC.TrimVerifier
const W0 = Base.get_world_counter()   # the world of the reader as built
const DONE = Ref(0)
@eval V function shadow_reader4(codeinfos::Vector{Any}, @nospecialize(owner), mis::Vector{Any}, errors, parents)
    Main.inspect(codeinfos, owner, mis)
    return Base.invoke_in_world(Main.W0, shadow_reader4, codeinfos, owner, mis, errors, parents)
end
function inspect(codeinfos, owner, mis)
    DONE[] += 1
    DONE[] == 1 || return
    reached, _ = V.shadow_reach(owner, mis, codeinfos)
    stats = Dict{String,Int}()
    shown = 0
    for r in reached, row in r.rows, t in row.targets
        t isa Core.MethodInstance || continue
        tr = CC.target_record(t, owner, false)
        tr === nothing || (stats["resolved"] = get(stats, "resolved", 0) + 1; continue)
        chain = String[]
        c = isdefined(t, :cache) ? t.cache : nothing
        while c isa Core.CodeInstance
            push!(chain, string(c.owner === owner ? "check" : c.owner === nothing ? "julia" : typeof(c.owner), ":",
                                c.max_world == typemax(UInt) ? "valid" : "ended", ":", CC.call_record(c) === nothing ? "norec" : "rec"))
            c = isdefined(c, :next) ? c.next : nothing
        end
        k = isempty(chain) ? "no code" : join(chain, ",")
        stats[k] = get(stats, k, 0) + 1
        if shown < 12
            shown += 1
            println("  target ", t, " of ", r.mi, " pc ", row.pc, " kind ", row.kind, ": ", k)
        end
    end
    println("instance targets in the first check's reach: ", stats)
end
@eval Main using ODECore
M = Base.invokelatest(getglobal, Main, :ODECore)
rep = Base.invokelatest(TraitWorld.check_fully_typed, M; own = true)
println("done")
