# debug: gate n74's lines in I1's direction (the ODE program with callbacks), part 2: the targets of `_sync_out!`'s row at
# `setproperty!(…, :u_modified, …)` in the check's records, and the code the check has for that instance (owner, worlds,
# code, record): why the record's reach misses it.
#     ENV VERIFY=0 ODE_PLAIN=0 julia --project=<env-demo> n74i1b.jl <the app>
using TraitWorld
const CC = Base.Compiler
include(ARGS[1])
world = Base.get_world_counter()
sig = Tuple{typeof(Main.main), Vector{String}}
mi = CC.specialize_method(Base._methods_by_ftype(sig, 1, world)[1])
base = TraitWorld._build_base()
world = Base.get_world_counter()
keep = CC.ClosedCheck(base; package = false)
errors, parents = TraitWorld._with_build_settings(() -> CC.closed_check(Any[mi], world, base; keep))
println("errors ", length(errors))
function reach(entry)
    work = Any[]; seen = IdSet{Any}(); out = Any[]
    for f in (true, false)
        r0 = CC.target_record(entry, keep, f); r0 === nothing || push!(work, r0)
    end
    while !isempty(work)
        r = pop!(work); r in seen && continue; push!(seen, r); push!(out, r)
        for row in r.rows, t in row.targets
            tr = CC.target_record(t, r.owner, r.facts); tr === nothing || push!(work, tr)
        end
    end
    return out
end
recs = reach(mi)
println("records reached ", length(recs))
function ciinfo(ci::Core.CodeInstance)
    inf = isdefined(ci, :inferred) ? getfield(ci, :inferred) : :undef
    string("CI owner=", ci.owner === keep ? "check" : ci.owner === nothing ? "session" : typeof(ci.owner),
           " worlds ", ci.min_world, ":", ci.max_world == typemax(UInt) ? "∞" : ci.max_world,
           " edge_only=", CC.is_edge_only(ci), " inferred=", typeof(inf), " record=", CC.call_record(ci) !== nothing,
           " rettype=", ci.rettype, " effects=", CC.decode_effects(ci.ipo_purity_bits))
end
seenmi = IdSet{Any}()
for r in recs
    m = r.mi.def
    (m isa Method && m.name === :_sync_out!) || continue
    println("\nrecord ", r.mi, " const=", r.constframe, " facts=", r.facts)
    for row in r.rows
        println("  row pc ", row.pc, " kind ", row.kind, " flags ", row.flags, " below ", row.below, " callee ", row.callee,
                " argtypes ", row.argtypes)
        for t in row.targets
            if t isa Core.CodeInstance
                println("    -> ", CC.get_ci_mi(t), "\n       ", ciinfo(t))
                push!(seenmi, CC.get_ci_mi(t))
            else
                println("    -> ", typeof(t), " ", t isa CC.CallRecord ? t.mi : t)
                t isa Core.MethodInstance && push!(seenmi, t)
            end
        end
    end
end
for m in seenmi
    occursin("setproperty!", string(m)) || continue
    println("\nthe instance ", m, ": its code")
    isdefined(m, :cache) || (println("  no cache"); continue)
    ci = m.cache
    while true
        println("  ", ciinfo(ci))
        isdefined(ci, :next) || break
        ci = ci.next
    end
    println("  record_code_of(check, facts=false): ", CC.record_code_of(m, keep, false) === nothing ? "none" : "found")
end
