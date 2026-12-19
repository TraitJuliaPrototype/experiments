# The guarantee, a fault: the member nested six levels has an operation whose result is outside the declared one, and
# its check fails. A run that stops before it returns; a run that reaches it raises the member's `ImplementError` at its
# use, whether the member was checked ahead or left past the bound.
struct GW{P}; x::P; end
gsz(w::GW) = 1
gsz(w::GW{GW{GW{GW{GW{GW{Int}}}}}}) = "a String"
gnext(w::GW) = LEFT[] > 0 ? (LEFT[] -= 1; 1 + down(GW(w))) : 0
@implement Grow GW{P} where {P}
function act()
    LEFT[] = 4
    v = down(GW(1))                       # reaches GW^5
    println("run of 4 levels: ", v)
    LEFT[] = 8
    return down(GW(1))                    # reaches GW^6: raises
end
const EXPECT = (value = 4, raises = nest(GW, Int, 6), checked = Any[nest(GW, Int, k) for k in 1:5], unchecked = Any[],
                left = true)
