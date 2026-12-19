# The control of foldgrow: the same without the declaration. Inference finds `deeper` foldable while the deeper
# member's call is resolved (within the bound) and not past it (the call left is not consistent).
struct GW{P}; x::Int; end
gsz(::GW) = 1
deeper(::Type{W}) where {W} = gtwice(GW{W}(1))
gnext(w::GW{P}) where {P} = D[] ? deeper(GW{P}) : 0
@implement Grow GW{P} where {P}
act() = gtwice(GW{Int}(1))
