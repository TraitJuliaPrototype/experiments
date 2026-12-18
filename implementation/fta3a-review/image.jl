# The Opus review of FT-A3 (a): P2, records in a package image. Run twice in fresh processes with the package's
# directory on the load path: the first writes the image, the second loads it and reads the records.
#     JULIA_LOAD_PATH=@:@stdlib:<this dir> julia --startup-file=no image.jl
const CC = Base.Compiler
say(xs...) = (println(xs...); flush(stdout))
t = @elapsed using RecPkg
say("# P2 image: julia ", Base.GIT_VERSION_INFO.commit_short, ", node ", gethostname(), "; using RecPkg ", round(t; digits = 2), " s")
code(mi) = (isdefined(mi, :cache) || return nothing; ci = mi.cache; while ci.owner !== nothing; isdefined(ci, :next) || return nothing; ci = ci.next; end; ci)
nrec = 0; ntot = 0
for m in methods(RecPkg.f).ms ∪ methods(RecPkg.g).ms ∪ methods(RecPkg.h).ms ∪ methods(RecPkg.pick).ms ∪
         methods(RecPkg.cp).ms ∪ methods(RecPkg.splatv).ms ∪ methods(RecPkg.big).ms
    for mi in Base.specializations(m)
        ci = code(mi)
        ci === nothing && continue
        global ntot += 1
        r = CC.call_record(ci)
        inf = ci.inferred
        say("  ", mi, ": record ", r === nothing ? "none" : string(length(r.rows), " rows, settled memo ", r.settled,
            ", kinds ", [Int(row.kind) for row in r.rows], ", targets ", sum(length(row.targets) for row in r.rows; init = 0),
            ", target types ", unique(typeof.(reduce(vcat, [row.targets for row in r.rows]; init = Any[])))),
            "; code ", inf === nothing ? "trees discarded" : typeof(inf))
        r === nothing || (global nrec += 1)
    end
end
# the records of every code instance of the package's own methods and of what they reach
all = 0; withrec = 0
Base.visit(Core.methodtable) do m
    m.module === RecPkg || return
    for mi in Base.specializations(m)
        ci = code(mi); ci === nothing && continue
        global all += 1
        CC.call_record(ci) === nothing || (global withrec += 1)
    end
end
say("P2 RecPkg's instances with code: ", all, ", with a record ", withrec)
# a record made again in this session for the same instance (on demand), against the image's
for (fn, T) in ((RecPkg.f, (Vector{Any},)), (RecPkg.cp, (Vector{Any},)), (RecPkg.splatv, (Vector{Int},)))
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(fn), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
    ci = code(mi)
    r0 = ci === nothing ? nothing : CC.call_record(ci)
    r1, how = CC.call_record_on_demand(mi, Base.get_world_counter(), CC.mi_policy_facts(mi))
    k0 = r0 === nothing ? nothing : [(Int(x.pc), Int(x.kind), Int(x.flags)) for x in r0.rows]
    k1 = r1 === nothing ? nothing : [(Int(x.pc), Int(x.kind), Int(x.flags)) for x in r1.rows]
    say("P2 ", nameof(fn), ": on demand ", how, "; rows alike with the image's ", k0 == k1, k0 == k1 ? "" : string(": image ", k0, " on demand ", k1))
end
# the targets of the loaded records: is each code instance the one its instance's cache holds, and valid now?
incache(ci) = (mi = CC.get_ci_mi(ci); isdefined(mi, :cache) || return false; c = mi.cache;
               while true; c === ci && return true; isdefined(c, :next) || return false; c = c.next; end)
for m in methods(RecPkg.f).ms ∪ methods(RecPkg.h).ms ∪ methods(RecPkg.splatv).ms ∪ methods(RecPkg.big).ms ∪ methods(RecPkg.pick).ms
    for mi in Base.specializations(m)
        ci = code(mi); ci === nothing && continue
        r = CC.call_record(ci); r === nothing && continue
        for row in r.rows, t in row.targets
            t isa Core.CodeInstance || continue
            say("  target of ", mi.def.name, " pc ", row.pc, ": ", CC.get_ci_mi(t), " in its instance's cache ", incache(t),
                ", valid now ", t.max_world == typemax(UInt), ", min_world ", Int(t.min_world), ", an edge of the caller ",
                any(e -> e === t, ci.edges), ", code ", isdefined(t, :inferred) ? typeof(t.inferred) : "-")
        end
    end
end
