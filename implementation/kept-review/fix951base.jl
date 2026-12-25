# `fix951.jl` for the base, where the one table is `operation_instances`: the notes travel with the answer, `closed_invalidate_callers!` stays as it is
let src = read(joinpath(Sys.BINDIR, "..", "..", "Compiler", "src", "abstractinterpretation.jl"), String)
    a = findfirst("\nfunction const_prop_call(interp::AbstractInterpreter,", src)[2]; b = findnext("\nend\n", src, a)[end]
    text = src[a:b]; old = "@assert inf_result.linfo === mi \"MethodInstance for cached inference result does not match\"\n"
    @assert occursin(old, text)
    global const RV_CPC = Meta.parse(replace(text, old => old * "        inf_result in RV_OPERATION && note_closed_operation!(sv)\n"; count = 1))
end
Core.eval(Core.Compiler, quote
    const RV_OPERATION = IdSet{Any}()
    function note_closed_operation!(sv::AbsIntState)
        frame = sv
        while true
            mi = frame_instance(frame)
            mi isa MethodInstance && push!(closed_tables().operation_instances, mi)
            if frame isa InferenceState
                is_cached(frame) && break
                push!(RV_OPERATION, frame.result)
            end
            frame = frame_parent(frame)
            frame === nothing && break
        end
        return nothing
    end
    $RV_CPC
end)
unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
