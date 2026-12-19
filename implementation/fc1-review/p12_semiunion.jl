# fc1-review p12 (E-613, the addendum): p10's SemiUnion, where the record flags the member's branch disjoint and the
# build's check names nothing: every fault the check lists, and main's code as the check compiles it.
#     julia --project=<TraitWorld> p12_semiunion.jl
using TraitWorld
const CC = Base.Compiler
println("# p12: julia ", Base.GIT_VERSION_INFO.commit_short)
module SemiUnion
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? (s.x > 0 ? "one" : :one) : s.x
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, 0x01) % Int)
end
mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(SemiUnion.main), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
world = Base.get_world_counter()
keep = CC.ClosedCheck(nothing)
errors, parents = CC.closed_check(Any[mi], world, nothing; keep)
println("faults the check lists: ", length(errors))
for (warn, e) in errors
    println("  warn ", warn, " ", typeof(e), " ", first(replace(sprint(show, e), "\n" => " "), 300))
end
for ci in keep.codes
    m = CC.get_ci_mi(ci)
    m.def isa Method && m.def.name in (:main, :write) && parentmodule(m.def) === SemiUnion || continue
    println("code: ", m, " rettype ", ci.rettype, " inferred ", typeof(ci.inferred))
    src = ci.inferred
    src isa String && (src = try CC._uncompressed_ir(ci, src) catch; nothing end)
    if src isa Core.CodeInfo
        for (i, st) in enumerate(src.code)
            println("    ", i, ": ", first(string(st), 200), " :: ", src.ssavaluetypes isa Vector ? src.ssavaluetypes[i] : "")
        end
    end
end
# main's code by the program's mode (the check's interpreter), optimized
interp = CC.NativeInterpreter(world; mode = keep.mode)
old = CC.CLOSED_ACTIVE[]
try
    CC.CLOSED_ACTIVE[] = keep
    src, rt = only(Base.code_typed_by_type(Tuple{typeof(SemiUnion.main), Vector{String}}; optimize = true, interp))
    println("main by the program's mode: ")
    for (i, st) in enumerate(src.code)
        println("  ", i, ": ", first(string(st), 200), " :: ", src.ssavaluetypes[i])
    end
catch err
    println("(not derived: ", first(sprint(showerror, err), 200), ")")
finally
    CC.CLOSED_ACTIVE[] = old
end
CC.closed_drop!(keep, world)
println("p12: done")
