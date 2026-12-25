# The rule that findings 951 and 952 lack, laid into the running compiler, in its general form: a note belongs to the answer (the `InferenceResult`),
# and whoever takes the answer takes all its notes. One function for the four kinds: the members read, "no member" met, an operation's call, what is read
# of the program. (`closed_invalidate_callers!` and `closed_end_callers!` are as the stage has them.)
Core.eval(Core.Compiler, quote
    const RV_NOTES = IdDict{Any,Vector{Any}}()            # an answer that is not cached, with its notes: (kind, set, members then)
    # the note at `sv`: with each answer up to the first cached frame, and with each instance up to it
    function rv_note!(sv::AbsIntState, kind::Symbol, @nospecialize(X), @nospecialize(x))
        t = closed_tables(); check = closed_active() isa ClosedCheck
        frame = sv
        while true
            last = frame isa InferenceState && is_cached(frame)
            if frame isa InferenceState && !last
                l = get!(() -> Any[], RV_NOTES, frame.result)
                any(@nospecialize(n) -> n[1] === kind && n[2] === X, l) || push!(l, Core.svec(kind, X, x))
            end
            mi = frame_instance(frame)
            if mi isa MethodInstance
                if kind === :operation
                    push!(t.operation_instances, mi)
                elseif kind === :none
                    check && push!(t.no_member_read, mi)
                elseif kind === :members && check
                    read = get!(() -> IdDict{Any,Vector{Any}}(), t.members_read, mi)
                    haskey(read, X) || (read[X] = x)
                end
            end
            if kind === :reads
                frame isa InferenceState || (frame = frame_parent(frame); frame === nothing && break; continue)
                interp = frame.interp
                c = interp isa NativeInterpreter ? interp.mode.owner : nothing
                (c isa ClosedCheck && c.kept !== nothing) || return nothing
                push!(c.reads, last ? frame.linfo : frame.result)
                (last && c.noted !== nothing) && push!(c.noted::Vector{Any}, Pair{Any,Any}(frame.linfo, x))
            end
            last && break
            frame = frame_parent(frame)
            frame === nothing && break
        end
        return nothing
    end
    rv_take!(sv::AbsIntState, @nospecialize(answer)) = (for n in get(RV_NOTES, answer, ()); rv_note!(sv, n[1], n[2], n[3]); end; nothing)
    note_reads_program!(sv::AbsIntState, why::Symbol) = rv_note!(sv, :reads, nothing, why)
    closed_read_members!(sv::AbsIntState, @nospecialize(X), cands::Vector{Any}) = (closed_tables().candidate_counts[X] = length(cands); rv_note!(sv, :members, X, cands))
    closed_meets_no_member!(sv::AbsIntState) = (closed_tables().no_member_met = true; rv_note!(sv, :none, nothing, nothing))
    note_closed_operation!(sv::AbsIntState) = (note_reads_program!(sv, :members); rv_note!(sv, :operation, nothing, nothing))
    return_localcache_result(interp::AbstractInterpreter, inf_result::InferenceResult, sv::AbsIntState) = (rv_take!(sv, inf_result); const_prop_result(inf_result))
end)
unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
