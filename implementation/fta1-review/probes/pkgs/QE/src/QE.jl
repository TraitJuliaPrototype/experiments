# Probe Q5i: a closed abstract type of Julia's joins the older set (traits §5.9): an older member, an older set, so the
# switch walks it, keeping no state. Memory{Int} <: DenseVector{Int} is now under X.
module QE
using Traits
import QX
Traits.declare_membership(DenseVector{T} where T, QX.X, @__MODULE__)
end
