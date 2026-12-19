# A member whose operation calls a generated function whose expansion reaches no member: is it refused?
struct GW{P}; x::Int; end
gsz(::GW) = 1
@generated deeper(w::GW{P}) where {P} = :(2)
gnext(w::GW) = D[] ? deeper(w) : 0
@implement Grow GW{P} where {P}
act() = gtwice(GW{Int}(1))
