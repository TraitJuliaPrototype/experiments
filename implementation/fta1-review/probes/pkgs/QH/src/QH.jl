# Probe Q1: code compiled at the set in an image that does not see QB: its lookup at Tuple{typeof(g), RX} has one match
# and drops nothing, so it records no absence edge for (RX, AbsOld).
module QH
import QA
h(@nospecialize(x::QA.RX)) = QA.g(x)
precompile(h, (QA.RX,))
end
