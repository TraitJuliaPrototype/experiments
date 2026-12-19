# fc1, E-612: reader 1's lines in I1's direction that no class named, in package checks: `==(::UInt32, ::UInt8)`,
# `Base._isannotated(::String)`, `Base._join_preserve_annotations(::Vector{String}, ::String)`. A package's check (as
# the library makes one: the stop at a declaration on) of entries that reach them; for each, its bits, its rows with
# their infos' kinds, and the calls the check's optimized code keeps, with their statements' flags.
const CC = Base.Compiler
f1(x::UInt32, y::UInt8) = x == y
f2(s::String) = Base._isannotated(s)
f3(v::Vector{String}, d::String) = Base._join_preserve_annotations(v, d)
inst(f, T...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
world = Base.get_world_counter()
keep = CC.ClosedCheck(nothing; package = true, modular = true, root = Main)
CC.closed_check(Any[inst(f1, UInt32, UInt8), inst(f2, String), inst(f3, Vector{String}, String)], world, nothing; keep)
for ci in keep.codes
    mi = CC.get_ci_mi(ci)
    n = mi.def isa Method ? mi.def.name : :none
    n in (:(==), :_isannotated, :_join_preserve_annotations) || continue
    (n === :(==) && !(mi.specTypes <: Tuple{Any, UInt32, Union{UInt8, UInt16, UInt32, UInt64}})) && continue
    e = CC.decode_effects(ci.ipo_purity_bits)
    r = CC.call_record(ci)
    println("== ", mi, " | nodyncall ", CC.is_nodyncall(e), " | record answer ", r === nothing ? "-" : CC.record_answer(r))
    r === nothing || for row in r.rows
        println("   row pc ", row.pc, " kind ", row.kind, " flags ", string(row.flags; base = 16), " below ", row.below,
                " callee ", row.callee, " targets ", length(row.targets))
    end
    src = try Base._uncompressed_ir(ci, ci.inferred) catch; nothing end
    if src isa Core.CodeInfo
        for (i, st) in enumerate(src.code)
            Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke) || continue
            println("   code ", i, ": ", st, " :: ", src.ssavaluetypes[i], " flags ", string(src.ssaflags[i]; base = 16),
                    (src.ssaflags[i] & CC.IR_FLAG_OPEN_SET) != 0 ? " (open set: resolved by the program's build)" : "")
        end
    else
        println("   (no code kept)")
    end
end
CC.closed_drop!(keep, world)
