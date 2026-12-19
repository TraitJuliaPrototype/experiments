# Termination, an integer parameter that decreases: NW{N} reaches NW{N-1}. `type_more_complex` lets a smaller
# non-negative integer through (as inference does for `f(::Val{N}) = f(Val(N-1))`), so the queue follows NW{40} down
# to NW{0} and leaves NW{-1}: as many checks as the integer's value. NDOWN sets the start.
struct NW{N}; x::Int; end
gsz(::NW) = 1
gnext(w::NW{N}) where {N} = D[] ? gtwice(NW{N - 1}(w.x)) : 0
@implement Grow NW{N} where {N}
const NDOWN = parse(Int, get(ENV, "NDOWN", "40"))
act() = gtwice(NW{NDOWN}(1))
