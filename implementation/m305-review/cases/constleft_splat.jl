# As constleft, through a splat (`Core._apply_iterate`, which the inliner rewrites to a call).
struct GW{P}; x::P; end
gsz(w::GW) = 1
gnext(w::GW) = D[] ? gtwice((GW(w),)...) : 0
gnext(w::GW{GW{GW{Int}}}) = "a String"
@implement Grow GW{P} where {P}
function act()
    v = gtwice(GW(1))
    println("run of the root: ", v)
    D[] = true
    return gnext(Base.inferencebarrier(GW(GW(1))))   # gnext at GW^2 by dispatch: the code GW^2's check inferred
end
