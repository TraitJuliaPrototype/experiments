# fc1, E-612: reader 1's unnamed lines inside the library's package check of TableCore (TraitWorld 96a41bb): the
# library's shadow entry point after the check (`_shadow_reader5(keep, st, world)`) is replaced by a dump of the check's
# code instances of `==` at unsigned integers, `_isannotated(::String)` and `_join_preserve_annotations`: their bits,
# rows (with each row's info kind) and the calls the check's code keeps, with the open-set flag.
#     JULIA_RECORD_SHADOW=<file> julia --project=<fc1/env> other2.jl
using TraitWorld
const CC = Base.Compiler
const TW = TraitWorld
function dump_codes(keep)
    for ci in keep.codes
        ci isa Core.CodeInstance || continue
        mi = CC.get_ci_mi(ci)
        n = mi.def isa Method ? mi.def.name : :none
        ok = (n === :(==) && mi.specTypes <: Tuple{Any, Unsigned, Unsigned}) || n === :_isannotated || n === :_join_preserve_annotations
        ok || continue
        e = CC.decode_effects(ci.ipo_purity_bits)
        r = CC.call_record(ci)
        println("== ", mi, " | nodyncall ", CC.is_nodyncall(e), " | record answer ", r === nothing ? "-" : CC.record_answer(r))
        r === nothing || for row in r.rows
            println("   row pc ", row.pc, " kind ", row.kind, " flags ", string(row.flags; base = 16), " below ", row.below,
                    " callee ", row.callee, " targets ", [t isa Core.CodeInstance ? string("ci ", CC.get_ci_mi(t), " dyn ", !CC.is_nodyncall(CC.decode_effects(t.ipo_purity_bits))) : string(typeof(t)) for t in row.targets])
        end
        src = try Base._uncompressed_ir(ci, ci.inferred) catch; nothing end
        src isa Core.CodeInfo || (println("   (no code kept)"); continue)
        for (i, st) in enumerate(src.code)
            Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke) || continue
            println("   code ", i, ": ", st, " :: ", src.ssavaluetypes[i], (src.ssaflags[i] & CC.IR_FLAG_OPEN_SET) != 0 ? " (open set)" : "")
        end
    end
end
@eval TW _shadow_reader5(keep, st::_BoundaryState, world::UInt) = Main.dump_codes(keep)
using TraitTables
rep = TW.check_fully_typed(TraitTables.TableCore; own = true)
println("check done: fully typed ", isfullytyped(rep))
