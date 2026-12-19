# M4 holds: two families in turn, the edge repeated, each member no more complex than the member of its family it is
# compared with: each is queued.
struct Pm{T}; x::T; end
struct Qm{T}; x::T; end
gsz(::Pm) = 1
gsz(::Qm) = 1
gnext(p::Pm{Int}) = D[] ? gtwice(Qm(1)) : 0
gnext(q::Qm{Int}) = D[] ? gtwice(Pm(1.0)) : 0
gnext(p::Pm{Float64}) = D[] ? gtwice(Qm(1.0)) : 0
gnext(q::Qm{Float64}) = D[] ? gtwice(Pm(Int8(1))) : 0
gnext(p::Pm{Int8}) = 0
@implement Grow Pm{T} where {T}
@implement Grow Qm{T} where {T}
act() = gtwice(Pm(1))
const EXPECT = (value = 2, checked = Any[Pm{Int}, Qm{Int}, Pm{Float64}, Qm{Float64}, Pm{Int8}], unchecked = Any[], left = false)
