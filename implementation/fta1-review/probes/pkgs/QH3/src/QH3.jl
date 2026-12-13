# Probe Q7: code compiled where M is a member and QB2's method does not exist: its lookup at Tuple{typeof(g), M} has
# one match, g(::RX), whose instance is at Tuple{typeof(g), RX}. Loaded after QB2, its edge is right only if the
# validation looks up again.
module QH3
import QA, QM0
h3(x::QM0.M) = QA.g(x)
precompile(h3, (QM0.M,))
end
