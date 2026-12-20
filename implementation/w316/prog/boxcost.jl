# w316 (E-673): what a box at a member whose check passes costs. Over a vector of 10^7 integers, in functions compiled
# at `Vector{Int}`: the box made where its operation is called, `gsz(Dynamic{Grow}(GW(x)))`; the box passed on to a
# function of its own (`@noinline`, at `Dynamic{Grow}`: the box escapes, allocated); and the member's own call
# `gsz(GW(x))` (plain code on the build, the baseline). The allocations, the minimum of five timed runs after a warm-up,
# and the code's calls and allocations (`code_typed`).
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct GW{P}; x::P; end
gsz(w::GW) = 2 + (w.x & 1)
@implement Grow GW{P} where {P}
function boxsum(xs)
    s = 0
    for x in xs
        s += gsz(Dynamic{Grow}(GW(x)))
    end
    return s
end
@noinline through(d::Dynamic{Grow}) = gsz(d)
function boxpass(xs)
    s = 0
    for x in xs
        s += through(Dynamic{Grow}(GW(x)))
    end
    return s
end
function plainsum(xs)
    s = 0
    for x in xs
        s += gsz(GW(x))
    end
    return s
end
@noinline function timed(f, xs)
    t0 = time_ns()
    r = f(xs)
    return r, (time_ns() - t0) / 1e6
end
xs = collect(1:10^7)                          # a global the functions are not compiled with
for (name, f) in (("box", boxsum), ("boxpass", boxpass), ("plain", plainsum))
    r, _ = timed(f, xs)                       # warm-up: compiled, checked
    a = @allocated f(xs)
    t = minimum(timed(f, xs)[2] for _ in 1:5)
    code = string(code_typed(f, (Vector{Int},))[1])
    ncalls = count(l -> occursin(r"\b(invoke|dynamic)\b", l), split(code, '\n'))
    nnew = count(l -> occursin("%new(", l), split(code, '\n'))
    println("boxcost: ", name, " result ", r, "; allocated ", a, " bytes; min of 5 ", round(t, digits = 3),
            " ms; code: ", ncalls, " calls, ", nnew, " new")
    get(ENV, "W316_TYPED", "") == "1" && println("boxcost: ", name, " typed: ", replace(code, '\n' => ' ', r"\s+" => ' '))
end
println("boxcost: the library's answer at GW{Int64}: ",
        let r = get(TraitWorld._CHECKED, (GW{Int64}, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end)
