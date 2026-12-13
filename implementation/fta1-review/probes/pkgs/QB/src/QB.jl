# Probe Q1: a later package's closed abstract type and a method of QA's function at it (its own type: no pirate).
# A closed type is more specific than an open set, so g(::AbsOld) wins at any type in both.
module QB
import QA
abstract type AbsOld end
QA.g(@nospecialize(x::AbsOld)) = :abs
end
