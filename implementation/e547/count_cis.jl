# E-547: the CodeInstances of Julia's own owner in the loaded image, by policy, with or without machine
# code; the same for the compiler's own modules
const FACTSBIT = 0x20
iscomp(mod::Module) = (mod === Base.Compiler || (parentmodule(mod) !== mod && mod !== Base && mod !== Main && mod !== Core && iscomp(parentmodule(mod))))
cnt = Dict{Tuple{Bool,Symbol,Bool},Int}()
Base.visit(Core.methodtable) do m
    c = iscomp(m.module)
    for mi in Base.specializations(m)
        ci = isdefined(mi, :cache) ? mi.cache : nothing
        while ci !== nothing
            if ci.owner === nothing
                k = (c, (ci.flags & FACTSBIT) != 0 ? :facts : :plain, ci.invoke != C_NULL)
                cnt[k] = get(cnt, k, 0) + 1
            end
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
end
println(basename(unsafe_string(Base.JLOptions().image_file)), ":")
for c in (false, true), p in (:plain, :facts)
    println("  ", c ? "the compiler" : "the rest    ", " ", p, ": ", get(cnt, (c, p, true), 0), " with code, ", get(cnt, (c, p, false), 0), " without")
end
