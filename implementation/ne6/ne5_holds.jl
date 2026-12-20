# ne5's entry predicate (TraitWorld 333f358, `src/bounds.jl:139` to 192), defined in the process over the engine's (the
# tripwire's controls: ctl_holds_ne5.jl, ctl_cores_ne5.jl). The engine's source is not changed.
using TraitWorld
@eval TraitWorld.Bounds begin
function _ne5_holds_standin(st::State, @nospecialize(T), depth::Int)
    depth > 12 && return false
    T isa TypeVar && return _ne5_holds_standin(st, T.ub, depth + 1) || _ne5_holds_standin(st, T.lb, depth + 1)
    T isa Type || return false
    isstandin(st, T) && return true
    r = get(st.memo, T, nothing)
    r === nothing || return r
    r = if T isa Union
        _ne5_holds_standin(st, T.a, depth + 1) || _ne5_holds_standin(st, T.b, depth + 1)
    elseif T isa UnionAll
        _ne5_holds_standin(st, T.var.ub, depth + 1) || _ne5_holds_standin(st, T.var.lb, depth + 1) || _ne5_holds_standin(st, T.body, depth + 1)
    elseif T isa DataType
        any(p -> _ne5_holds_standin(st, p, depth + 1), T.parameters)
    else
        false
    end
    st.memo[T] = r
    return r
end
holds_standin(st::State, @nospecialize(T)) = _ne5_holds_standin(st, T, 0)
function _ne5_holds(st::State, @nospecialize(a), d::Int)
    d > 10 && return false
    (a isa Type || a isa TypeVar || a isa Core.TypeofVararg) && return holds_standin(st, a)
    a isa Const && return _ne5_holds_val(st, a.val, d + 1)
    if a isa CC.PartialStruct
        holds_standin(st, a.typ) && return true
        for f in a.fields
            _ne5_holds(st, f, d + 1) && return true
        end
        return false
    end
    (a isa CC.Conditional || a isa CC.InterConditional) && return _ne5_holds(st, a.thentype, d + 1) || _ne5_holds(st, a.elsetype, d + 1)
    a isa CC.LimitedAccuracy && return _ne5_holds(st, a.typ, d + 1)
    a isa CC.PartialOpaque && return holds_standin(st, a.typ) || _ne5_holds(st, a.env, d + 1)
    a isa CC.PartialTypeVar && return holds_standin(st, a.tv)
    (a isa CC.MustAlias || a isa CC.InterMustAlias) && return _ne5_holds(st, a.fldtyp, d + 1) || _ne5_holds(st, a.vartyp, d + 1)
    return holds_standin(st, widenconst(a))
end
holds(st::State, @nospecialize(a)) = _ne5_holds(st, a, 0)
function _ne5_holds_val(st::State, @nospecialize(v), d::Int)
    d > 10 && return false
    (v isa Type || v isa TypeVar) && return holds_standin(st, v)
    if v isa Tuple || v isa Core.SimpleVector
        length(v) > 32 && return false
        for x in v
            _ne5_holds_val(st, x, d + 1) && return true
        end
        return false
    end
    return holds_standin(st, typeof(v))
end
holds_val(st::State, @nospecialize(v)) = _ne5_holds_val(st, v, 0)
end
