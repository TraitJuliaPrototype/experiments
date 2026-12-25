# open issue 322: the instances of Julia's compiler that the library's load ends, by the interpreter in their signature, and the compiler's reads of an
# interpreter from a field of abstract type.   julia --project=<TraitWorld> split322.jl
inv = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
using TraitWorld
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
const CC = Base.Compiler
mis = unique(filter(x -> x isa Core.MethodInstance && x.def isa Method && parentmodule(x.def) === CC, inv))
ps(mi) = (Base.unwrap_unionall(mi.specTypes)::DataType).parameters
kind(mi) = any(p -> p === CC.NativeInterpreter, ps(mi)) ? "at NativeInterpreter" : any(p -> p === CC.AbstractInterpreter, ps(mi)) ? "at AbstractInterpreter" : "names no interpreter"
println("distinct instances ", length(mis))
for k in ("at NativeInterpreter", "at AbstractInterpreter", "names no interpreter")
    v = filter(m -> kind(m) == k, mis); println(rpad(k, 26), length(v))
    c = Dict{Symbol,Int}(); for m in v; c[m.def.name] = get(c, m.def.name, 0) + 1; end
    println("    ", join(["$a $b" for (a, b) in first(sort(collect(c); by = x -> -x[2]), 14)], ", "))
end
