# Probe P5: an image with a set of its own, a method of the older function at it, and an older member: the pair (Int, X)
# has a side new with the image, and changes older code (d(1) now selects d(::X)) through the image's own method.
module P5B
using Traits, P5A
@trait X
P5A.d(::X) = :x
Traits.declare_membership(Int, X, @__MODULE__)
end
