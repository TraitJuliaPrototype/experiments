# after.jl <package…> : small.jl after unrelated packages: which of the library's reporting code (outside the deep class) their load ended, and what the first warning then costs
using TraitWorld; const W167 = joinpath(@__DIR__, "..", "w167"); include(joinpath(W167, "flags.jl")); using .W167Flags: g2, natives
function code()
    out = Core.CodeInstance[]
    Base.visit(Core.methodtable) do m
        nameof(Base.moduleroot(m.module)) === :TraitWorld || return
        for mi in Base.specializations(m); mi isa Core.MethodInstance && append!(out, natives(mi)); end
    end
    out
end
const BEFORE = code(); for p in ARGS; @eval using $(Symbol(p)); end
const ENDED = filter(ci -> ci.max_world != typemax(UInt), BEFORE)
const K = Ref{Any}(1)
@warn_not_fully_typed f(n::Int) = K[] + n
t = time_ns(); f(1); dt = round((time_ns() - t) / 1e9; digits = 2)
println("AFTER ", isempty(ARGS) ? "nothing" : join(ARGS, " "), ": first warning ", dt, " s; of the library's ", length(BEFORE), " instances ", length(ENDED), " ended, ", count(g2, ENDED), " of them deep",
        isempty(ENDED) ? "" : ": " * join(unique(string(Base.Compiler.get_ci_mi(ci).def.name) for ci in ENDED), " "))
