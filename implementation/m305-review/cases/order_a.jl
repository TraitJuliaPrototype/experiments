# Order of discovery, the cached code: the queue checks GW^1, GW^2 and leaves GW^3 in GW^2's check, so the code of
# `gnext` at GW^2, inferred there and cached, holds a dynamic call. Then `fully_typed` of `gnext` at GW^2, and the
# instance's code (run_case.jl's `code:` line). Beside order_b, where `gnext` at GW^2 is compiled first at a root.
struct GW{P}; x::P; end
gsz(w::GW) = 1
gnext(w::GW) = D[] ? gtwice(GW(w)) : 0
@implement Grow GW{P} where {P}
function act()
    v = gtwice(GW(1))
    r = fully_typed(gnext, (GW{GW{Int}},))
    println("fully typed gnext at GW^2: ", isfullytyped(r))
    return v
end
