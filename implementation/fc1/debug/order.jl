# fc1, E-611 (F4): where the marking of Dict's check depends on what was checked before or with it. Runs the check of
# `dict` alone several times and with its target that had no code as an entry, and prints, for each check, the marking
# of `_checkaxs`'s rows read at both and why (the instance's and the frame's answers, the targets with no code).
const CC = Base.Compiler
dict(n::Int) = (d = Dict{String,Int}(); for i in 1:n; d[string(i)] = i; end; d)
inst(f, T...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
function check(label, mis)
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    CC.closed_check(Any[mis...], world, nothing; keep)
    n = 0; nb = 0; ni = 0
    for ci in keep.codes
        r = CC.call_record(ci); r === nothing && continue
        for row in r.rows
            row.flags & CC.CRF_BOTH != 0 && (nb += 1)
            row.flags & CC.CRF_INLINE != 0 && (ni += 1)
        end
        if r.mi.def.name === :_checkaxs
            for row in r.rows
                println("  ", label, " _checkaxs pc ", row.pc, " kind ", row.kind, " flags ", string(row.flags; base = 16),
                        " targets ", [t isa CC.CallRecord ? "frame" : string(typeof(t)) for t in row.targets],
                        " frames ", row.frames === nothing ? 0 : length(row.frames))
                if row.frames !== nothing
                    for fr in row.frames
                        println("     frame ", fr.mi, " settled below ", CC.settled_below(fr), " why ", CC.TrimVerifier.shadow_why_unsettled(fr))
                    end
                end
                for t in row.targets
                    t isa CC.CallRecord && continue
                    println("     target ", t, " settled ", CC.target_settled(t, r.owner, r.facts),
                            " record ", CC.target_record(t, r.owner, r.facts) !== nothing)
                    tr = CC.target_record(t, r.owner, r.facts)
                    tr === nothing || println("       why ", CC.TrimVerifier.shadow_why_unsettled(tr))
                end
            end
        end
    end
    println(label, ": codes ", length(keep.codes), " both ", nb, " inline ", ni)
    CC.closed_drop!(keep, world)
end
d = inst(dict, Int)
p = inst(print, IOContext{IOBuffer}, Int64)
check("alone 1", [d]); check("alone 2", [d]); check("print first", [p, d]); check("alone 3", [d]); check("print last", [d, p]); check("alone 4", [d])
