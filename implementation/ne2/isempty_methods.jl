# Which of `isempty`'s methods Julia's own inference does not end on, each at its declared signature (open issue 318's
# hang, E-649): a line per method before its inference, with the time it took.
using TraitWorld
@eval using ODECore
ms = Base._methods_by_ftype(Tuple{typeof(isempty), Any}, 60, Base.get_world_counter())
println(ms === nothing ? "more than 60 methods" : string(length(ms), " methods of isempty at Any"))
for mm in ms
    print(mm.method.sig, " (", mm.method.module, " ", mm.method.file, ":", mm.method.line, ") ... "); flush(stdout)
    t = @elapsed Base.Compiler.typeinf_type(Base.Compiler.NativeInterpreter(), Base.Compiler.specialize_method(mm))
    println(round(t; digits = 3), " s"); flush(stdout)
end
