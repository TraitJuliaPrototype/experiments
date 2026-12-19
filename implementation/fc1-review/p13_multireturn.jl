# fc1-review p13 (E-613, the addendum): an inlined member's body with more than one return. `ir_inline_item!` types the
# phi that joins the body's returns by the call's own type (`argextype(SSAValue(idx), compact)`), which at an operation's
# split is the declared result; `ir_inline_unionsplit!` then reads the branch's value as within the declaration and puts
# neither `Core._declared_wider` nor `Core._declared_disjoint`. (a) the program check's code of p2's `Wide` (the byte not
# constant: the instance's body, returns "one" and `s.x`); (b) the same split in a session's fully typed code, run.
#     julia --project=<TraitWorld> p13_multireturn.jl [a|b]
using TraitWorld
const CC = Base.Compiler
println("# p13: julia ", Base.GIT_VERSION_INFO.commit_short, " part ", ARGS[1])
module PWide
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : s.x
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, UInt8(length(args))) % Int)
end
if ARGS[1] == "a"
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(PWide.main), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    errors, _ = CC.closed_check(Any[mi], world, nothing; keep)
    println("faults the check lists: ", length(errors), " ", [typeof(e[2]) for e in errors])
    for ci in keep.codes
        m = CC.get_ci_mi(ci)
        (m.def isa Method && m.def.name === :main && parentmodule(m.def) === PWide) || continue
        src = ci.inferred
        src isa Core.CodeInfo || continue
        any(st -> Meta.isexpr(st, :call) && st.args[1] == Core.GlobalRef(Core, :isa), src.code) || any(st -> st isa Expr && st.head === :call && string(st.args[1]) == "isa", src.code) || continue
        println("the check's code of main:")
        for (i, st) in enumerate(src.code)
            println("    ", i, ": ", first(string(st), 200), " :: ", src.ssavaluetypes[i])
        end
    end
    CC.closed_drop!(keep, world)
else
    # a value known by the closed type with the contract in fully typed code: the split reads the declaration
    eval(Base.pushmeta!(:(fw(io::IO, b::UInt8) = write(io, b)), :fully_typed_warn))
    src, rt = only(Base.code_typed(fw, (IO, UInt8); optimize = true, interp = CC.NativeInterpreter(Base.get_world_counter(); facts = true)))
    println("fw's code by facts (", rt, "):")
    for (i, st) in enumerate(src.code)
        println("    ", i, ": ", first(string(st), 200), " :: ", src.ssavaluetypes[i])
    end
    flush(stdout)
    r = Base.invokelatest(fw, PWide.S(7), 0x02)
    println("fw(S(7), 0x02) = ", r, " :: ", typeof(r))
    flush(stdout)
    r = try Base.invokelatest(fw, PWide.S(7), 0x01) catch e; e end
    println("fw(S(7), 0x01) returns a value of type ", typeof(r), "; isa String ", r isa String, "; isa Int ", r isa Int)
    flush(stdout)
    println("as Int: ", try string(r::Int) catch e; sprint(showerror, e) end)
end
println("p13: done")
