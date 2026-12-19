# Open issue 307, the other order: AW{Int} first (its check queues BW{Int}, typed as inferred), then BW{Int}.
struct AW{P}; x::P; end
struct BW{P}; x::P; end
gsz(::AW) = 1
gnext(a::AW) = D[] ? 1 + down(BW(a.x)) : 0
gsz(::BW) = "a String"
gnext(::BW) = 0
@implement Grow AW{P} where {P}
@implement Grow BW{P} where {P}
function act()
    v = gtwice(Base.inferencebarrier(AW(1)))
    try
        gtwice(Base.inferencebarrier(BW(1)))
    catch e
        println("BW second: ", typeof(e))
    end
    return v
end
