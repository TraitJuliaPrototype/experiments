# The raise classifier's reading of Julia's own inference (open issue 340): each statement typed `Union{}` in the native
# frame of a call that always raises, with its call's information.
const CC = Base.Compiler
mutable struct Cell; n::Int; end
for sig in (Tuple{typeof(error), String, Int}, Tuple{typeof(setproperty!), Cell, Symbol, String}, Tuple{typeof(error), String})
    ms = Base._methods_by_ftype(sig, -1, Base.get_world_counter())
    for mm in ms
        mi = CC.specialize_method(mm)
        fr = Base.invoke_in_typeinf_world(CC.typeinf_frame, CC.NativeInterpreter(), mi, false)
        println(sig, " => ", typeof(fr), " ", fr isa CC.InferenceState ? fr.result.result : "")
        fr isa CC.InferenceState || continue
        for pc in eachindex(fr.src.code)
            fr.ssavaluetypes[pc] === Union{} || continue
            println("  ", pc, ": ", fr.src.code[pc], "  info ", typeof(fr.stmt_info[pc]))
        end
    end
end
