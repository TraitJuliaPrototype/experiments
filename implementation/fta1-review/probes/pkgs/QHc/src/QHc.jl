# Probe Q7: code at a concrete member: its edge (Tuple{typeof(g), S0} -> g(::RX)'s instance at Tuple{typeof(g), RX},
# widened by @nospecialize) validates at load by a full lookup, after which `jl_promote_mi_to_current` sets the
# instance's fast path: "at Tuple{typeof(g), RX} only g(::RX)".
module QHc
import QA
hc(x::QA.S0) = QA.g(x)
precompile(hc, (QA.S0,))
end
