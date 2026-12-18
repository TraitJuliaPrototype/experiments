# (review) the dynamic call the record does not explain: ==(::T, ::WeakRef)'s optimized code, and its calls as inference met them
const CC = Base.Compiler
for (f, tt) in ((==, Tuple{Method, WeakRef}), (==, Tuple{Core.TypeName, WeakRef}))
    println("== ", f, tt)
    ci, rt = only(Base.code_typed_by_type(Tuple{typeof(f), tt.parameters...}; optimize = true))
    for (i, st) in enumerate(ci.code)
        (Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke)) && println("  optimized ", i, ": ", st, " :: ", ci.ssavaluetypes[i])
    end
    ui, _ = only(Base.code_typed_by_type(Tuple{typeof(f), tt.parameters...}; optimize = false))
    for (i, st) in enumerate(ui.code)
        println("  as written ", i, ": ", st, " :: ", ui.ssavaluetypes[i])
    end
    ms = Base._methods_by_ftype(Tuple{typeof(==), tt.parameters[1], Any}, -1, Base.get_world_counter())
    println("  methods of == at (", tt.parameters[1], ", Any): ", length(ms), " ", [m.method.sig for m in ms])
    println("  effects (optimized) ", Base.infer_effects(f, tt))
end
