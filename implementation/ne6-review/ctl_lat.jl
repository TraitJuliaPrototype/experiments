# The review of ne6's own control of the tripwire (question 3; not a fix, the engine's source is not changed): in this
# process the entry's predicate reads a `PartialStruct` by its type alone, not its fields (a different blind spot from
# ne5's predicate, which the stage's control restores). The tripwire, with its own walk, must find each statement the
# entry then sees at no stand-in. Then ../ne6/corpus.jl.
using TraitWorld
@eval TraitWorld.Bounds function _holds_lat(st::State, @nospecialize(a), d::Int)
    d > CUT && return undecided()
    (a isa Type || a isa TypeVar || a isa Core.TypeofVararg) && return _holds_type(st, a, d)
    a isa Const && return _holds_value(st, a.val, d + 1)
    a isa CC.PartialStruct && return _holds_type(st, a.typ, d + 1)      # (the control: no field read)
    (a isa CC.Conditional || a isa CC.InterConditional) &&
        return _or(_holds_lat(st, a.thentype, d + 1), _holds_lat(st, a.elsetype, d + 1))
    a isa CC.LimitedAccuracy && return _holds_lat(st, a.typ, d + 1)
    a isa CC.PartialOpaque && return _or(_holds_type(st, a.typ, d + 1), _holds_lat(st, a.env, d + 1))
    a isa CC.PartialTypeVar && return _holds_type(st, a.tv, d + 1)
    (a isa CC.MustAlias || a isa CC.InterMustAlias) &&
        return _or(_holds_lat(st, a.fldtyp, d + 1), _holds_lat(st, a.vartyp, d + 1))
    return undecided()
end
include(joinpath(@__DIR__, "..", "ne6", "corpus.jl"))
