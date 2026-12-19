# The guarantee, a fault within the bound: the member nested two levels fails its check, which the queue runs ahead.
# A run that reaches it raises its `ImplementError` at its use.
struct GW{P}; x::P; end
gsz(w::GW) = 1
gsz(w::GW{GW{Int}}) = "a String"
gnext(w::GW) = LEFT[] > 0 ? (LEFT[] -= 1; 1 + down(GW(w))) : 0
@implement Grow GW{P} where {P}
function act()
    v = down(GW(1))                       # LEFT is 0: no level
    println("run of 0 levels: ", v)
    LEFT[] = 3
    return down(GW(1))                    # reaches GW^2: raises
end
const EXPECT = (value = 0, raises = nest(GW, Int, 2), checked = Any[nest(GW, Int, 1)], unchecked = Any[], left = nothing)
