# what Julia's inference says of a call whose generator raises
using TraitWorld
const B = TraitWorld.Bounds; const CC = Base.Compiler
module G; using TraitWorld; @trait_module; export e
@generated g(y) = push!(Int[], "x")
function e(x::Int)::Int
    g(x)
    return 0
end
end
@eval B function CC.typeinf_edge(interp::BoundsInterp, m::Method, @nospecialize(at), sp::Core.SimpleVector, sv::AbsIntState, c::Bool, l::Bool)
    r = @invoke CC.typeinf_edge(interp::AbstractInterpreter, m, at, sp, sv, c, l)
    println("edge ", at, " ready ", isready(r), " ", isready(r) ? (r[].rt, r[].exct, r[].edge, r[].edgecycle, r[].edgelimited) : ""); r
end
r = Base.invokelatest(B.check_bounds, G)
println([(v.method.name, v.verdict, v.faults) for v in r.verdicts])
