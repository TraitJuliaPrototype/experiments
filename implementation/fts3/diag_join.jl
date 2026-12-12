# FT-S3: which settled call under TableCore.colindex leaves `join`'s annotated path open (diagnosis)
using TraitWorld, TraitTables
const TW = TraitWorld; const CC = Base.Compiler
TC = TraitTables.TableCore
TW._CODES_PROBE[] = Any[]; empty!(TW._SETTLED_PROBE)
cs = TW._check_methods(Method[which(TC.colindex, (TC.Table, String))]; root = TC, walk = false)
println("faults: ", [f.what for f in cs[1].faults])
w = Base.get_world_counter()
for x in TW._SETTLED_PROBE
    tt = x[2]; m = x[3]
    mi = CC.specialize_method(CC.findsup(tt, CC.method_table(CC.NativeInterpreter(w)))[1])
    ci = ccall(:jl_rettype_inferred, Any, (Any, Any, UInt, UInt), nothing, mi, w, w)
    println("settled: ", tt, "  in ", x[1] isa Core.MethodInstance ? x[1].def.name : x[1], "; cached ", ci isa Core.CodeInstance ? CC.cached_return_type(ci) : "none")
end
