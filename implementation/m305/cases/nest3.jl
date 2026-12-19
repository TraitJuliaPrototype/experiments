# M2 holds: a member noted inside a check, of another family than its noter's, more complex than it, with no edge
# repeated on the chain (three families, each's operation reaching the next): each is queued.
struct Circle{P}; x::P; end
struct Scaled{S}; s::S; end
struct Rotated{S}; s::S; end
gsz(::Circle) = 1
gsz(::Scaled) = 1
gsz(::Rotated) = 1
gnext(c::Circle) = D[] ? gtwice(Scaled(c)) : 0
gnext(s::Scaled) = D[] ? gtwice(Rotated(s)) : 0
gnext(r::Rotated) = 0
@implement Grow Circle{P} where {P}
@implement Grow Scaled{S} where {S}
@implement Grow Rotated{S} where {S}
act() = gtwice(Circle(1))
const EXPECT = (value = 2, checked = Any[Circle{Int}, Scaled{Circle{Int}}, Rotated{Scaled{Circle{Int}}}], unchecked = Any[],
                left = false)
