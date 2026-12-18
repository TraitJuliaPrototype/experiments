# FT-A3 (a): the shadow's reach with instance targets resolved by the build's code, loaded into the built shadow and run
# on ODECore's check (the definitions of ../recordshadow at the next commit)
using TraitWorld
const CC = Base.Compiler
const V = CC.TrimVerifier
Core.eval(V, Meta.parseall(read(joinpath(@__DIR__, "reach_new.jl"), String)))
@eval Main using ODECore
M = Base.invokelatest(getglobal, Main, :ODECore)
rep = Base.invokelatest(TraitWorld.check_fully_typed, M; own = true)
for (k, v) in sort!(collect(V.shadow_totals()); by = first); println(rpad(k, 34), " ", v); end
