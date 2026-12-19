# Termination, a member reached by a constant's evaluation: `deeper` is declared foldable (true of the program: it
# returns 2), so inference evaluates `deeper(GW{P})` at the constant type while it infers the check of GW^k: the
# evaluation calls the method at the set at GW^(k+1). Past the bound that call is left to dispatch, and runs there.
struct GW{P}; x::Int; end
gsz(::GW) = 1
Base.@assume_effects :foldable deeper(::Type{W}) where {W} = gtwice(GW{W}(1))
gnext(w::GW{P}) where {P} = D[] ? deeper(GW{P}) : 0
@implement Grow GW{P} where {P}
act() = gtwice(GW{Int}(1))
