# Termination, an integer parameter that grows: NW{N} reaches NW{N+1}.
struct NW{N}; x::Int; end
gsz(::NW) = 1
gnext(w::NW{N}) where {N} = D[] ? gtwice(NW{N + 1}(w.x)) : 0
@implement Grow NW{N} where {N}
act() = gtwice(NW{2}(1))
