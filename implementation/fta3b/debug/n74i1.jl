# debug: gate n74's two lines in I1's direction (the ODE program with callbacks): the build's chain of callers up to
# the "no method" in convert(::Type{Union{Nothing, Tsit5Steps}}, …), the record's rows at each frame of the caller's
# statement, and why the call is read where it is (settled below of the instance and of the constant's frame).
#     ENV VERIFY=0 ODE_PLAIN=0 julia --project=<env-demo> n74i1.jl <the app>
using TraitWorld
const CC = Base.Compiler
const V = CC.TrimVerifier
include(ARGS[1])
world = Base.get_world_counter()
sig = Tuple{typeof(Main.main), Vector{String}}
mi = CC.specialize_method(Base._methods_by_ftype(sig, 1, world)[1])
base = TraitWorld._build_base()
world = Base.get_world_counter()
keep = CC.ClosedCheck(base; package = false)
errors, parents = TraitWorld._with_build_settings(() -> CC.closed_check(Any[mi], world, base; keep))
println("errors ", length(errors))
const NEW = isdefined(CC, :SettledBelow)
sbq(r) = NEW ? Int(CC.settled_below(CC.SettledBelow(), r)) : CC.settled_below(r)
# every record the entry reaches, unpruned (targets and constant frames)
function reach(entry)
    work = Any[]; seen = IdSet{Any}(); out = Any[]
    r0 = CC.target_record(entry, keep, true); r0 === nothing && (r0 = CC.target_record(entry, keep, false))
    r0 === nothing || push!(work, r0)
    while !isempty(work)
        r = pop!(work); r in seen && continue; push!(seen, r); push!(out, r)
        for row in r.rows
            for t in row.targets
                tr = CC.target_record(t, r.owner, r.facts); tr === nothing || push!(work, tr)
            end
        end
    end
    return out
end
recs = reach(mi)
println("records reached ", length(recs))
tname(t) = t isa CC.CallRecord ? string("frame:", t.mi, " sb=", sbq(t)) : t isa Core.CodeInstance ? string("ci:", CC.get_ci_mi(t)) :
           t isa Core.MethodMatch ? string("match:", t.spec_types) : string(typeof(t), ":", t)
for (warn, e) in errors
    e isa V.NoMethod || continue
    s = e.site
    m = CC.get_ci_mi(s.codeinst)
    occursin("Tsit5Steps", string(m)) || continue
    println("\nFAULT ", m, " stmt ", s.stmtidx, " warn ", warn, ": ", replace(s.desc, "\n" => " "))
    ci = s.codeinst
    for lvl in 1:5
        up = get(parents, ci, nothing)
        up === nothing && (println("  [no caller]"); break)
        pci, pidx = up
        println("  caller ", CC.get_ci_mi(pci), " stmt ", pidx)
        try
            src = pci.inferred; src isa Core.CodeInfo || (src = CC._uncompressed_ir(pci)); println("    build stmt: ", src.code[pidx])
        catch err
            println("    (no source: ", typeof(err), ")")
        end
        for (d, pc) in V.shadow_written_frames(pci.debuginfo, pidx)
            fm = V.shadow_frame_mi(d); fm === nothing && continue
            println("    frame ", fm, " @", pc)
            for r in recs
                r.mi === fm || continue
                println("      record const=", r.constframe, " facts=", r.facts, " sb=", sbq(r), " rows ", length(r.rows),
                        " at pc: ", count(row -> row.pc == pc, r.rows))
                for row in r.rows
                    row.pc == pc || continue
                    println("        row kind ", row.kind, " flags ", row.flags, " (inline ", (row.flags & CC.CRF_INLINE) != 0,
                            ", both ", (row.flags & CC.CRF_BOTH) != 0, ") below ", row.below, " callee ", row.callee)
                    for t in row.targets
                        println("          -> ", tname(t))
                        if t isa CC.CallRecord && t.constframe
                            # the instance the frame is of: its record and why it is not settled
                            ir = CC.target_record(t.mi, t.owner, t.facts)
                            println("             instance record: ", ir === nothing ? "none" : string("sb=", sbq(ir)))
                            ir === nothing || println("             why: ", V.shadow_why_unsettled(ir))
                            println("             frame why: ", V.shadow_why_unsettled(t))
                        end
                    end
                end
            end
        end
        ci = pci
    end
end
