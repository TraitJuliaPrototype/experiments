# w316-review (E-680): what Julia's own system image was compiled with, instance by instance: every native CodeInstance
# live in the latest world, with its result type, exception type, effects and the size of its inferred code. Two builds
# that differ only in the compiler's treatment of constant results (next d5d6167518 and w316) differ only where that
# treatment changed what inference concluded for Base, Core, the Compiler and the standard libraries in the image.
#     julia --startup-file=no cidump.jl <out file>
# One line per instance, sorted: `<specTypes> \t <rettype> \t <exctype> \t <effects> \t <inferred bytes>`.
out = ARGS[1]
lines = String[]
w = Base.get_world_counter()
Base.visit(Core.methodtable) do m
    for mi in Base.specializations(m)
        mi isa Core.MethodInstance || continue
        isdefined(mi, :cache) || continue
        ci = mi.cache
        while true
            if ci.owner === nothing && ci.max_world >= w
                inf = isdefined(ci, :inferred) ? ci.inferred : nothing
                nb = inf isa String ? sizeof(inf) : inf isa Vector{UInt8} ? length(inf) : inf isa Core.CodeInfo ? -1 : 0
                eff = Base.Compiler.decode_effects(ci.ipo_purity_bits)
                push!(lines, string(mi.specTypes, "\t", ci.rettype, "\t", ci.exctype, "\t",
                                    sprint(show, eff), "\t", nb))
            end
            isdefined(ci, :next) || break
            ci = ci.next
        end
    end
end
sort!(lines)
open(out, "w") do io
    for l in lines
        println(io, l)
    end
end
println("cidump: ", length(lines), " instances, world ", w, ", ", Base.GIT_VERSION_INFO.commit_short)
