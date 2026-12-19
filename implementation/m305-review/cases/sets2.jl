# Termination, several sets: GW is a member of Grow and of Grow2; Grow's check of GW^k reaches GW^(k+1) at Grow2, and
# Grow2's check reaches GW^(k+1) at Grow: the family is the type's name at a set, so the edge alternates between sets.
@trait Grow2 begin
    hsz(x::Grow2)::Int
end
htwice(x::Grow2) = 2 * hsz(x)
struct GW{P}; x::P; end
gsz(::GW) = 1
gnext(w::GW) = D[] ? htwice(GW(w)) : 0
hsz(w::GW) = D[] ? gtwice(GW(w)) : 1
@implement Grow GW{P} where {P}
@implement Grow2 GW{P} where {P}
act() = gtwice(GW(1))
