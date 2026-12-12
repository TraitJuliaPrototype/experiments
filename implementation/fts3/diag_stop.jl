# FT-S3: why a declared call at concrete types is not settled in a package check (diagnosis)
using TraitWorld
const CC = Base.Compiler
w = Base.get_world_counter()
c = CC.ClosedCheck(nothing; package = true)
interp = CC.NativeInterpreter(w; closed = c)
println("closed_modular ", CC.closed_modular(interp), "; trusted(repr) ", CC.declared_entries_trusted(typeof(repr).name),
        "; c.modular ", c.modular, "; interp type ", typeof(interp))
tt = Tuple{typeof(repr), Int}
println("findsup ", CC.findsup(tt, CC.method_table(interp)))
m = CC.findsup(tt, CC.method_table(interp))[1]
mi = CC.specialize_method(m)
println("cached ", ccall(:jl_rettype_inferred, Any, (Any, Any, UInt, UInt), nothing, mi, w, w))
include_string(Main, "module D1; using TraitWorld; @warn_not_fully_typed @trait_module; export describe; describe(x::Int)::String = repr(x); end")
TraitWorld._CODES_PROBE[] = Any[]; empty!(TraitWorld._SETTLED_PROBE)
r = check_fully_typed(D1; own = true)
println("settled ", length(TraitWorld._SETTLED_PROBE), "; codes ", length(TraitWorld._CODES_PROBE[]), "; fully typed ", isfullytyped(r))
println(join(unique([string(mi.def.module, ".", mi.def.name) for mi in TraitWorld._CODES_PROBE[] if mi.def isa Method])[1:min(end, 30)], " "))
# by hand: declared_call_result at a frame of describe
mi2 = CC.specialize_method(first(methods(D1.describe)), Tuple{typeof(D1.describe), Int}, Core.svec())
fr = CC.InferenceState(CC.InferenceResult(mi2), :no, interp)
println("declared_call_result ", CC.declared_call_result(interp, tt, fr), "; reads ", CC.reads_declarations(interp, fr))
