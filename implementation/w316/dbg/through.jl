# w316 (E-673): why `boxpass` differs: the code of `through(d::Dynamic{Grow}) = gsz(d)` after the boxes ran, the split's
# candidates of `Grow`, and the member's answer.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct GW{P}; x::P; end
gsz(w::GW) = 2 + (w.x & 1)
@implement Grow GW{P} where {P}
@noinline through(d::Dynamic{Grow}) = gsz(d)
function boxpass(xs)
    s = 0
    for x in xs
        s += through(Dynamic{Grow}(GW(x)))
    end
    return s
end
println("through: ", boxpass(collect(1:1000)))
println("through: candidates of Grow: ", ccall(:jl_candidates_of, Any, (Any,), Grow))
println("through: the answer at GW{Int64}: ", let r = get(TraitWorld._CHECKED, (GW{Int64}, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end)
println("through: typed: ", replace(string(code_typed(through, (Dynamic{Grow},))[1]), '\n' => ' ', r"\s+" => ' '))
