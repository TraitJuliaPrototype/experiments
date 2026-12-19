# M3 holds: a direct recursion of one family whose members are no more complex than their noters (a parameter of no
# parameters each time): each is queued, and the queue ends where the members end.
struct Flip{P}; x::P; end
gsz(w::Flip) = 1
gnext(w::Flip{Int}) = D[] ? gtwice(Flip(1.0)) : 0
gnext(w::Flip{Float64}) = D[] ? gtwice(Flip(Int8(1))) : 0
gnext(w::Flip{Int8}) = D[] ? gtwice(Flip(Int16(1))) : 0
gnext(w::Flip{Int16}) = 0
@implement Grow Flip{P} where {P}
act() = gtwice(Flip(1))
const EXPECT = (value = 2, checked = Any[Flip{Int}, Flip{Float64}, Flip{Int8}, Flip{Int16}], unchecked = Any[], left = false)
