# As constleft, through a caller compiled after the check that inlines `gnext` at GW^2 (its body holds the call left).
struct GW{P}; x::P; end
gsz(w::GW) = 1
gnext(w::GW) = D[] ? gtwice(GW(w)) : 0
gnext(w::GW{GW{GW{Int}}}) = "a String"
@implement Grow GW{P} where {P}
@inline viaouter(w) = gnext(w) + 0
function act()
    v = gtwice(GW(1))
    println("run of the root: ", v)
    D[] = true
    return Base.invokelatest(() -> viaouter(GW(GW(1))))
end
