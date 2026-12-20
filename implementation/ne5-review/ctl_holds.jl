# The review's control of question 1's finding F1 (not a fix: the engine's source is not changed): in this process the
# entry's predicate denies where it cannot read (`holds_standin` past its depth, `holds` past its depth, a tuple longer
# than 32) and reads a constant's fields (an immutable value Julia made a constant of), then ../ne5/corpus.jl. Rows R1 to
# R3 must then be refused: the class closes at the engine's own predicate, from an `AbstractInterpreter`.
using TraitWorld
@eval TraitWorld.Bounds begin
function holds_standin(st::State, @nospecialize(T), depth::Int = 0)
    depth > 12 && return true
    T isa TypeVar && return holds_standin(st, T.ub, depth + 1) || holds_standin(st, T.lb, depth + 1)
    T isa Type || return false
    isstandin(st, T) && return true
    r = get(st.memo, T, nothing)
    r === nothing || return r
    r = if T isa Union
        holds_standin(st, T.a, depth + 1) || holds_standin(st, T.b, depth + 1)
    elseif T isa UnionAll
        holds_standin(st, T.var.ub, depth + 1) || holds_standin(st, T.var.lb, depth + 1) || holds_standin(st, T.body, depth + 1)
    elseif T isa Core.TypeofVararg
        isdefined(T, :T) && holds_standin(st, T.T, depth + 1)
    elseif T isa DataType
        any(p -> holds_standin(st, p, depth + 1), T.parameters)
    else
        false
    end
    depth == 0 && (st.memo[T] = r)
    return r
end
function holds_val(st::State, @nospecialize(v), d::Int)
    d > 10 && return true
    (v isa Type || v isa TypeVar) && return holds_standin(st, v)
    if v isa Tuple || v isa Core.SimpleVector
        for x in v
            holds_val(st, x, d + 1) && return true
        end
        return false
    end
    holds_standin(st, typeof(v)) && return true
    t = typeof(v)
    if t isa DataType && !ismutabletype(t)
        for i in 1:nfields(v)
            isdefined(v, i) && holds_val(st, getfield(v, i), d + 1) && return true
        end
    end
    return false
end
end
include(joinpath(@__DIR__, "..", "ne5", "corpus.jl"))
