# Probe Q7: the method of QA's function at QB0's type (owned: no pirate). More specific than g(::RX) at any type in both.
module QB2
import QA, QB0
QA.g(@nospecialize(x::QB0.AbsOld)) = :abs
end
