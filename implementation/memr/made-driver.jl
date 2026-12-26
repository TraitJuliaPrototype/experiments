# The build's driver, which reports the objects that the program's code makes at a type not known there (part B, finding 1051), after the last round. A line for each such place:
# `MADE <type> | how | n | asks | in`. `how`: `named` (the type is computed as `F{typeof(x)...}`) or `other`; `n`: how many types it has by the members at its parameters' places, -1
# where they cannot be listed; `asks`: whether an object of it reaches a set, a raised value or a task. Nothing of the build changes: the count is over when it runs
const CC = Base.Compiler
Core.eval(CC, quote
function closed_report_saturated()
    t = closed_tables()
    a = ClosedArrivals()
    asked = BitSet()
    for p in t.flows
        P = p.first
        (P isa ClosedSite ? P === CLOSED_TASK_CODE || P.key === ClosedRaised : closed_typed_by_set(P)) || continue
        for b in closed_arrivals!(a, P)
            isodd(b) || continue
            w = (t.wide[b >> 1]::Pair{Any,Any}).first::WideField
            (P isa ClosedSite || closed_may_join(w.object, P)) && push!(asked, b)
        end
    end
    for k in 1:length(t.wide)
        y = t.wide[k]::Pair{Any,Any}
        y.second isa MadeType || continue
        w = y.first::WideField
        Ts = closed_made_types!(a, y.second, BitSet(1:2*length(t.wide)+1))
        mi = w.at isa Forgotten ? w.at.mi : w.at
        Core.println(Core.stderr, "MADE ", w.object, " | ", y.second.family === nothing ? "other" : "named", " | ", Ts === nothing ? -1 : length(Ts), " | ", 2k + 1 in asked ? "asks" : "-", " | ", mi)
    end
    return nothing
end
end)
include(joinpath(ENV["MEM_TREE"], "test", "trimming", "juliac-buildscript.jl"))
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
