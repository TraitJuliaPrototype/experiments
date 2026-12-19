# Order of discovery, the cached code: as order_a, but `gnext` at GW^2 is compiled first, at a root (no check in
# progress): GW^3 is noted there and queued, so the cached code calls it directly.
struct GW{P}; x::P; end
gsz(w::GW) = 1
gnext(w::GW) = D[] ? gtwice(GW(w)) : 0
@implement Grow GW{P} where {P}
function act()
    precompile(gnext, (GW{GW{Int}},))
    v = gtwice(GW(1))
    r = fully_typed(gnext, (GW{GW{Int}},))
    println("fully typed gnext at GW^2: ", isfullytyped(r))
    return v
end
