# CONTROL=ask: before the build's script, the two methods E-949 names are compiled at the compiler's world, timed
let C = Base.Compiler, w0 = unsafe_load(cglobal(:jl_typeinf_world, UInt))
    if get(ENV, "CONTROL", "") == "ask"
        TT = Tuple{C.var"#closed_choose#closed_nospecializeinfer_call##0"{Method, Core.SimpleVector, Bool, C.StmtInfo, Base.RefValue{Any}, C.Future{C.MethodCallResult}, C.Future{C.MethodCallResult}}, C.NativeInterpreter, C.InferenceState}
        for (tt, w) in ((TT, w0), (Tuple{typeof(C.verify_typeinf_trim), Base.IOStream, Vector{Any}, Bool}, Base.get_world_counter()))
            mi = C.specialize_method(only(Base._methods_by_ftype(tt, -1, w)))
            t = time_ns()
            ccall(:jl_call_in_typeinf_world, Any, (Ptr{Any}, Cint), Any[C.typeinf_ext_toplevel, mi, w, C.SOURCE_MODE_ABI, C.TRIM_SAFE], 5)
            Core.println(Core.stderr, "control: ", mi.def.name, " asked for in the script: ", (time_ns() - t) / 1e9, " s")
        end
    end
end
include(ENV["REAL_DRIVER"])
