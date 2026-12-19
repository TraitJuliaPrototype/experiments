# The guarantee at a call left whose result is a constant: `gtwice` at any GW is inferred as the constant 2, so the call
# left past the bound (GW^3, in GW^2's check) is typed Const(2). GW^3 has a fault in `gnext` (a String), which `gtwice`
# does not reach. A run that reaches the call must check GW^3 at dispatch and raise; a call folded to 2 would return 2.
struct GW{P}; x::P; end
gsz(w::GW) = 1
gnext(w::GW) = D[] ? gtwice(GW(w)) : 0
gnext(w::GW{GW{GW{Int}}}) = "a String"
@implement Grow GW{P} where {P}
function act()
    v = gtwice(GW(1))                 # the queue: GW^1, GW^2 checked; GW^3 left in GW^2's check
    println("run of the root: ", v)
    D[] = true
    return gnext(Base.inferencebarrier(GW(GW(1))))   # gnext at GW^2 by dispatch: the code GW^2's check inferred
end
