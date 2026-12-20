# w316 (E-673): what a box at a member whose check passes costs. `gsz(Dynamic{Grow}(GW(i)))` summed over a loop, in a
# function compiled at `Int`, against the member's own call `gsz(GW(i))` (plain code on the build): the allocations, the
# minimum of five timed runs after a warm-up, and the code's calls and allocations (`code_typed`).
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct GW{P}; x::P; end
gsz(w::GW) = 2 + (w.x & 1)
@implement Grow GW{P} where {P}
function boxsum(n)
    s = 0
    for i in 1:n
        s += gsz(Dynamic{Grow}(GW(i)))
    end
    return s
end
function plainsum(n)
    s = 0
    for i in 1:n
        s += gsz(GW(i))
    end
    return s
end
const N = 10^7
for (name, f) in (("box", boxsum), ("plain", plainsum))
    r = f(N)                                  # warm-up: compiled, checked
    a = @allocated f(N)
    t = minimum(@elapsed(f(N)) for _ in 1:5)
    code = string(code_typed(f, (Int,))[1])
    ncalls = count(l -> occursin(r"\b(invoke|dynamic)\b", l), split(code, '\n'))
    nnew = count(l -> occursin("%new(", l), split(code, '\n'))
    println("boxcost: ", name, " result ", r, "; allocated ", a, " bytes; min of 5 ", round(t * 1e3, digits = 3),
            " ms; code: ", ncalls, " calls, ", nnew, " new")
end
println("boxcost: the library's answer at GW{Int64}: ",
        let r = get(TraitWorld._CHECKED, (GW{Int64}, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end)
