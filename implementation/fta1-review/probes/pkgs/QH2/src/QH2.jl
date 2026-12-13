# Probe Q1: code compiled at the set in an image that does not see QB: its lookup at Tuple{typeof(g), RX} has one match
# and drops nothing, so it records no absence edge for (RX, AbsOld).
module QH2
import QA
h2(@nospecialize(x::QA.RX)) = QA.g(x)
precompile(h2, (QA.RX,))
end
