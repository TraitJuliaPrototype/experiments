# debug: the library's test "a recursion cycle through plain code" (test/fullytyped.jl) on the switch: the record's rows of
# `CycleTyped71.f`, which name `CyclePlain71.g(v, n - 1)` a call of an unknown function value
using TraitWorld
const CC = Base.Compiler
module CyclePlain71
const P = parentmodule(@__MODULE__)
@noinline hh(x) = x
g(v::Vector{Any}, n::Int) = n <= 0 ? 0 : hh(v[1])::Int + P.CycleTyped71.f(v, n - 1)
end
module CycleTyped71
using TraitWorld
import ..CyclePlain71
@enforce_fully_typed f(v::Vector{Any}, n::Int) = n <= 0 ? 0 : CyclePlain71.g(v, n - 1)
end
@show CycleTyped71.f(Any[1], 3)
world = Base.get_world_counter()
for (fn, sig) in ((CycleTyped71.f, Tuple{typeof(CycleTyped71.f), Vector{Any}, Int}), (CyclePlain71.g, Tuple{typeof(CyclePlain71.g), Vector{Any}, Int}))
    mi = CC.specialize_method(Base._methods_by_ftype(sig, 1, world)[1])
    println("\n== ", mi)
    for facts in (true, false)
        ci = CC.record_code_of(mi, nothing, facts)
        println("  session code facts=", facts, ": ", ci === nothing ? "none" : string("rettype ", ci.rettype, " record ", CC.call_record(ci) !== nothing))
        r = ci === nothing ? nothing : CC.call_record(ci)
        if r === nothing
            r, how = CC.call_record_on_demand(mi, world, facts)
            println("  on demand: ", how)
        end
        r === nothing && continue
        for row in r.rows
            println("    pc ", row.pc, " kind ", row.kind, " flags ", row.flags, " below ", row.below, " callee ", row.callee, " argtypes ", row.argtypes, " origin ", row.origin)
            for t in row.targets; println("      -> ", typeof(t), " ", t isa Core.CodeInstance ? CC.get_ci_mi(t) : t isa CC.CallRecord ? t.mi : t); end
        end
    end
end
src = Base.uncompressed_ast(only(methods(CycleTyped71.f)))
println("\nlowered f: "); foreach(println, src.code)
for (ci, rt) in code_typed(CycleTyped71.f, (Vector{Any}, Int); optimize = false)
    println("typed f: "); foreach(x -> println("  ", x[1], " :: ", x[2]), zip(ci.code, ci.ssavaluetypes))
end
r = fully_typed(CycleTyped71.f, (Vector{Any}, Int))
println(r.session_sites)
