using TraitWorld
const B = TraitWorld.Bounds
m = which(B.tripwire!, Tuple{Core.Compiler.InferenceState, B.State})
mi = Base.method_instance(B.tripwire!, Tuple{Core.Compiler.InferenceState, B.State})
ci = isdefined(mi, :cache) ? mi.cache : nothing
while ci !== nothing
    println("owner ", ci.owner, " inferred ", typeof(@atomic ci.inferred), " worlds ", ci.min_world, "-", ci.max_world)
    global ci = isdefined(ci, :next) ? ci.next : nothing
end
for opt in (true,)
    src, rt = only(code_typed(B.tripwire!, Tuple{Core.Compiler.InferenceState, B.State}; optimize = opt))
    ts = src.ssavaluetypes
    for (i, x) in enumerate(src.code)
        x isa Core.PhiNode && ts[i] === Bool || continue
        for v in x.values
            v isa Core.SSAValue && !(Core.Compiler.widenconst(ts[v.id]) <: Bool) || continue
            println("φ %", i, " :: ", ts[i], " value %", v.id, " :: ", ts[v.id])
            lines = split(sprint(show, src), '\n')
            k = findfirst(l -> occursin(Regex("%$(v.id)\\s+="), l), lines); foreach(println, lines[max(1, k-14):min(end, k+3)])
            k = findfirst(l -> occursin(Regex("%$i\\s+="), l), lines); foreach(println, lines[max(1, k-3):min(end, k+6)])
        end
    end
end
