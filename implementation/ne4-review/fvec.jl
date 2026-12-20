# The review of ne4, question 4: ODECore's FunctionVectorEventCallback outer constructor, every frame the check
# inferred for it (the world's notes, reached by the entry's edges or not), each frame's faults, and the typed calls of
# `convert` and `fieldtype` in each frame of the module's own code.
using TraitWorld, ODECore
const TW = TraitWorld; const B = TW.Bounds; const CC = Base.Compiler
ms = [m for m in TW.package_entries(ODECore) if m.name === :FunctionVectorEventCallback]
w = Base.get_world_counter()
r = check_bounds(ODECore; ms)
w2 = Base.get_world_counter()
println("worlds: before ", w, ", after ", w2)
for v in r.verdicts
    println("VERDICT ", v.verdict, " for ", v.method.sig, "\n   faults ", length(v.faults), ", frames read ", length(v.read))
end
for (wk, C) in B.CACHE
    owner = get(B.OWNER, wk, nothing)
    println("== world ", wk, ": ", length(C.notes), " frames with notes")
    for (mi, n) in C.notes
        (mi isa Core.MethodInstance && mi.def isa Method && mi.def.module === ODECore) || continue
        println(" frame ", first(string(mi.specTypes), 300))
        for f in n.faults; println("    FAULT ", f.kind, ": ", first(string(f.what), 250)); end
        for c in n.record; println("    CALL ", c.kind, " ", first(string(c.sig), 200)); end
        ci = owner === nothing ? nothing : B.owned_ci(mi, owner)
        src = ci === nothing ? nothing : ci.inferred
        if src isa Core.CodeInfo
            for (i, x) in enumerate(src.code)
                s = string(x)
                (occursin("convert", s) || occursin("fieldtype", s) || occursin("new(", s) || occursin(":new", s)) || continue
                println("    ", i, ": ", first(s, 160), " :: ", first(string(src.ssavaluetypes[i]), 140))
            end
        end
    end
end
