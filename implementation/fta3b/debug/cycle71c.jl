# debug: the cycle test's `f` inferred afresh by facts, against the session's code: is `CyclePlain71.g` known there?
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
world = Base.get_world_counter()
mi = CC.specialize_method(Base._methods_by_ftype(Tuple{typeof(CycleTyped71.f), Vector{Any}, Int}, 1, world)[1])
println("before the first call: session code ", CC.record_code_of(mi, nothing, true) === nothing ? "none" : "exists")
for facts in (true, false)
    interp = CC.NativeInterpreter(world; facts)
    for (ci, rt) in Base.code_typed_by_type(Tuple{typeof(CycleTyped71.f), Vector{Any}, Int}; optimize = false, interp)
        println("afresh facts=", facts, ": getproperty :: ", ci.ssavaluetypes[7], ", result ", rt)
    end
end
@show CycleTyped71.f(Any[1], 3)
ci = CC.record_code_of(mi, nothing, true)
r = CC.call_record(ci)
println("session code by facts: rettype ", ci.rettype, ", row at pc 10: ", [(row.kind, row.argtypes) for row in r.rows if row.pc == 10])
interp = CC.NativeInterpreter(Base.get_world_counter(); facts = true)
for (c, rt) in Base.code_typed_by_type(Tuple{typeof(CycleTyped71.f), Vector{Any}, Int}; optimize = false, interp)
    println("afresh after the call: getproperty :: ", c.ssavaluetypes[7], ", result ", rt)
end
rec, how = CC.call_record_on_demand(mi, Base.get_world_counter(), true)
println("on demand: ", how, " ", [(row.kind, row.argtypes) for row in rec.rows if row.pc == 10])
