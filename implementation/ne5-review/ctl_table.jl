# The review's control of the tripwire (question 2): the table of builtins removed in this process (Julia's own transfer
# function answers every builtin at a stand-in, and the engine's mark is not set), then ../ne5/corpus.jl. A tripwire that
# reads every statement at a stand-in must find each row whose refusal rests on the table. A control, not a fix: the
# engine's source is not changed.
using TraitWorld
@eval TraitWorld.Bounds function CC.builtin_tfunction(interp::BoundsInterp, @nospecialize(f), argtypes::Vector{Any},
                                                      sv::Union{AbsIntState,Nothing})
    return @invoke CC.builtin_tfunction(interp::AbstractInterpreter, f, argtypes, sv)
end
include(joinpath(@__DIR__, "..", "ne5", "corpus.jl"))
