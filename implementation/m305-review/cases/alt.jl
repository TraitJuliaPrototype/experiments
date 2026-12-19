# Termination, two families that alternate: FA{P} reaches GA{P} (same parameter, other family), GA{P} reaches FA{GA{P}}
# (one level deeper). The growth is copied from the noter, which `type_more_complex` lets through once (the noter is a
# source): the queue should end a step later than with two families that both grow.
struct FA{P}; x::P; end
struct GA{P}; x::P; end
gsz(::FA) = 1
gsz(::GA) = 1
gnext(f::FA{P}) where {P} = D[] ? gtwice(GA{P}(f.x)) : 0
gnext(g::GA{P}) where {P} = D[] ? gtwice(FA{GA{P}}(g)) : 0
@implement Grow FA{P} where {P}
@implement Grow GA{P} where {P}
act() = gtwice(FA(1))
