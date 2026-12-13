# Probe Q5i: code compiled at the set in an image: one match at Tuple{typeof(f), X}; Memory{Int} is dropped as a
# never_member type, with no absence edge (compiler §4.8: "no edge is needed ... their answer never changes").
module QK
import QF, QX
k(@nospecialize(x::QX.X)) = QF.f(x)
precompile(k, (QX.X,))
end
