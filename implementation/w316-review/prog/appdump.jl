# w316-review (E-682): a demonstrator's program run once in a session, then every native CodeInstance live in the
# latest world, as prog/cidump.jl writes them (`<specTypes> \t <rettype> \t <exctype> \t <effects> \t <inferred bytes>`),
# so that the code `next` and the fix compile for the same program can be compared instance by instance.
#     julia --project=<env_demo> appdump.jl <out file> <app.jl> [app args...]
out = ARGS[1]
include(ARGS[2])
main(ARGS[3:end])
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
                push!(lines, string(mi.specTypes, "\t", ci.rettype, "\t", ci.exctype, "\t",
                                    sprint(show, Base.Compiler.decode_effects(ci.ipo_purity_bits)), "\t", nb))
            end
            isdefined(ci, :next) || break
            ci = ci.next
        end
    end
end
sort!(lines)
open(io -> foreach(l -> println(io, l), lines), out, "w")
println("appdump: ", length(lines), " instances, world ", w, ", ", Base.GIT_VERSION_INFO.commit_short)
exit(0)   # (the program defines `@main`: without this, Julia would call it again with this script's arguments)
