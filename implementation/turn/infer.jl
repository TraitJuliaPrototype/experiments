# plain Julia's inference: every method of Base with a concrete-enough signature, inferred and optimized <n> times over, the callees from the caches. The
# instructions of one round are those of n = 3 less those of n = 1 (infer.sh).
const CC = Base.Compiler
ms = Method[]
Base.visit(m -> (m isa Method && Base.moduleroot(m.module) in (Base, Core) && !(parentmodule(m) in (CC,)) && m.sig isa DataType && m.nargs > 1 && push!(ms, m)), Core.methodtable)
sort!(ms; by = m -> (string(m.file), m.line, string(m.sig))); ms = ms[1:4:end]
infer(ms) = (n = 0; for m in ms; n += length(try Base.code_typed_by_type(m.sig) catch; () end); end; n)
for i in 1:parse(Int, ARGS[1]); global r = infer(ms); end
println(length(ms), " methods, ", r, " bodies")
