# Termination, a member reached by several chains: two roots AW{Int} and BW{Int}; both reach GW{AW{Int}} (AW's check
# first, BW's second, by order of discovery); GW's members reach both a deeper GW and BW{GW{…}}, whose check reaches
# GW{AW{GW{…}}}: a cycle through three families in which a member is noted again by another chain.
struct AW{P}; x::P; end
struct BW{P}; x::P; end
struct GW{P}; x::P; end
gsz(::AW) = 1
gsz(::BW) = 1
gsz(::GW) = 1
gnext(a::AW) = D[] ? gtwice(GW(a)) : 0
gnext(b::BW) = D[] ? gtwice(GW(AW(b.x))) : 0
gnext(g::GW) = D[] ? gtwice(GW(g)) + gtwice(BW(g)) : 0
@implement Grow AW{P} where {P}
@implement Grow BW{P} where {P}
@implement Grow GW{P} where {P}
act() = gtwice(AW(1)) + gtwice(BW(1))
