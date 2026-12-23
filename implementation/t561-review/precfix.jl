# (finding 623) The proposed repair, made in the session: with a frame, a union is asked part by part, as `meet_relied` asks it, and an intersection component by component; each pair is recorded.
let C = Base.Compiler
    @eval C hasintersect(@nospecialize(a), @nospecialize(b), sv::Union{Nothing,AbsIntState}) = begin
        intersects_now(a, b) && return true
        sv isa InferenceState && closed_program(sv.interp) && return false
        for x in uniontypes(a), y in uniontypes(b); part_blocked(x, y, sv) && return true; end
        return false
    end
    # what is in no component is not in the intersection: one component's absence is enough
    @eval C function part_blocked(@nospecialize(x), @nospecialize(y), sv)
        negative_fold_blocked(x, y, sv) || return false
        is_all_type(x) || return true
        for c in (unwrap_unionall(x)::DataType).parameters[1].parameters
            c = rewrap_unionall(c, x)
            intersects_now(c, y) || negative_fold_blocked(c, y, sv) || return false
        end
        return true
    end
    Base.invokelatest(C.activate_codegen!)
end
