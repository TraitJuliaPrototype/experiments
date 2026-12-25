# load.jl: what loading the library costs: `using TraitWorld` in this process, and what is kept in its image
t = time_ns(); using TraitWorld; t1 = time_ns()
println("using TraitWorld: ", round((t1 - t) / 1e6; digits = 1), " ms")
const TW = TraitWorld
if get(ENV, "COUNT", "") != ""
    n = [0, 0, 0]
    Base.visit(Core.methodtable) do m
        for mi in Base.specializations(m)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing
                if ci.owner === TW._BUILD_BASE
                    n[1] += 1; ci.max_world == typemax(UInt) && (n[2] += 1); ci.inferred isa String && (n[3] += 1)
                end
                ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    println("kept in caches: ", n[1], ", valid ", n[2], ", with code ", n[3])
    p = Base.pkgorigins[Base.PkgId(TraitWorld)].cachepath; println(p, " ", filesize(p), "  ", filesize(Base.ocachefile_from_cachefile(p)))
end
