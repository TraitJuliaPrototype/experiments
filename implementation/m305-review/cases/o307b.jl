# Open issue 307, the order probed (no growth: ends on next too). AW{Int}'s `gnext` reaches BW{Int} through `down`, a
# method at the set; BW{Int}'s check fails (`gsz` returns a String). Here BW{Int} is checked first (a use by dispatch,
# which raises), then AW{Int} by dispatch: its check infers `gnext` with the failed use typed `Any`.
struct AW{P}; x::P; end
struct BW{P}; x::P; end
gsz(::AW) = 1
gnext(a::AW) = D[] ? 1 + down(BW(a.x)) : 0
gsz(::BW) = "a String"
gnext(::BW) = 0
@implement Grow AW{P} where {P}
@implement Grow BW{P} where {P}
function act()
    try
        gtwice(Base.inferencebarrier(BW(1)))
    catch e
        println("BW first: ", typeof(e))
    end
    return gtwice(Base.inferencebarrier(AW(1)))     # AW{Int} holds: its gnext returns an Int or raises BW's failure
end
