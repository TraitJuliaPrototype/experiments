# FT-A3 (a): the rows of the records whose instance's name matches ARGS[1], in ODECore's first check, with their targets
using TraitWorld
const CC = Base.Compiler
const V = CC.TrimVerifier
Core.eval(V, Meta.parseall(read(joinpath(@__DIR__, "reach_new.jl"), String)))
const W0 = Base.get_world_counter()
const DONE = Ref(0)
const PAT = ARGS[1]
@eval V function shadow_reader4(codeinfos::Vector{Any}, @nospecialize(owner), mis::Vector{Any}, errors, parents)
    Main.show_rows(codeinfos, owner, mis)
    return nothing
end
tstr(t) = t isa CC.CallRecord ? "const:" * string(t.mi) : t isa Core.CodeInstance ? "ci:" * string(CC.get_ci_mi(t)) : "mi:" * string(t)
function show_rows(codeinfos, owner, mis)
    DONE[] += 1; DONE[] == 1 || return
    reached, _ = V.shadow_reach(owner, mis, codeinfos)
    for r in reached
        occursin(PAT, string(r.mi)) || continue
        println("== ", r.mi, r.constframe ? " (const)" : "", " settled ", r.settled)
        for row in r.rows
            println("   pc ", row.pc, " kind ", row.kind, " flags ", row.flags, " below ", row.below, " callee ",
                    row.callee === nothing ? "-" : row.callee, " targets ", join(map(tstr, row.targets), "; "),
                    row.argtypes === nothing ? "" : string(" args ", row.argtypes))
        end
    end
    # the build's code for the same pattern
    for x in codeinfos
        x isa Core.CodeInstance || continue
        occursin(PAT, string(CC.get_ci_mi(x))) && println("-- the build has ", CC.get_ci_mi(x))
    end
end
@eval Main using ODECore
M = Base.invokelatest(getglobal, Main, :ODECore)
rep = Base.invokelatest(TraitWorld.check_fully_typed, M; own = true)
