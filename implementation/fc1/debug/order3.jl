# fc1, E-611 (F4): after the end-of-check decision, the rows of Dict's check read at their constant's frame or at both,
# per order of the entries (the workqueue compiles the last entry first), with the answers asked after the check.
const CC = Base.Compiler
dict(n::Int) = (d = Dict{String,Int}(); for i in 1:n; d[string(i)] = i; end; d)
inst(f, T...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
d = inst(dict, Int)
p = inst(print, IOContext{IOBuffer}, Int64)
for (label, mis) in (("alone", [d]), ("[p, d]: d inferred first", [p, d]), ("[d, p]: p inferred first", [d, p]))
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    CC.closed_check(Any[mis...], world, nothing; keep)
    nund = 0; nb = 0
    for ci in keep.codes
        r = CC.call_record(ci); r === nothing && continue
        for row in r.rows
            row.flags & CC.CRF_UNDECIDED != 0 && (nund += 1)
            row.flags & CC.CRF_BOTH != 0 && (nb += 1)
        end
        r.mi.def.name === :_checkaxs || continue
        for row in r.rows
            row.frames === nothing && continue
            fr = row.frames[1]
            inst_t = [t for t in row.targets if !(t isa CC.CallRecord)]
            println("  ", label, ": _checkaxs pc ", row.pc, " flags ", string(row.flags; base = 16), " targets ", length(row.targets),
                    " | frame answer ", CC.settled_below(fr), " instance answer ",
                    isempty(inst_t) ? "-" : CC.instance_answer(CC.SettledBelow(), inst_t[1], r.owner, r.facts),
                    " inlinable ", CC.record_inlinable_mi(fr.mi))
            println("     why frame: ", first(CC.TrimVerifier.shadow_why_unsettled(fr), 300))
        end
    end
    println(label, ": rows undecided after the check ", nund, ", read at both ", nb, "; print's code ", CC.record_code_of(p, keep, false) !== nothing)
    CC.closed_drop!(keep, world)
end
