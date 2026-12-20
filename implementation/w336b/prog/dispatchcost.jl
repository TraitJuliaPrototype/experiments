# w336b (E-700, from ../../w336-review/prog/dispatchcost.jl, with a fourth shape `atset`: `hs(x::Grow, y)` at a passing
# member and `Val(i)`, a miss of a method at a set at each call, where the stage's cache invariant reads the pairs again).
# w336-review (E-695, from ../../w336/prog/dispatchcost.jl): dispatch's miss in plain code, with the library loaded (its member hook installed) or not. Each call is
# the first at its argument types, so each is a miss: the hook's look for a member in the call's types (at any depth on
# the fix, at the top on `next`), then the method lookup and a compile. Plain code: no member at any depth but what
# Base itself declares. The shapes: `flat` `h(Val(i))`; `nested` `h(([i], (i, Val(i))))`, a member of Base's sets (if
# any) inside a Vector and a Tuple. Prints the milliseconds of N first calls, then of N calls again (hits).
#     julia [--project=<TraitWorld>] dispatchcost.jl <with|without> <flat|nested> [N]
const WITH = ARGS[1] == "with"
WITH && @eval using TraitWorld
const SHAPE = ARGS[2]
if WITH
    @eval begin
        @trait Grow begin
            gsz(x::Grow)::Int
        end
        struct GW{P}; x::P; end
        gsz(w::GW) = 2
        @implement Grow GW{P} where {P}
        hs(x::Grow, y) = 1
    end
end
const N = parse(Int, get(ARGS, 3, "1000"))
h(x) = 1
mk(i) = SHAPE == "flat" ? Val(i) : SHAPE == "nested" ? ([i], (i, Val(i))) : (Ref(i), (i, Val(i)))   # nofree: a Ref, no membership below the top
function calls(r)
    s = 0
    t = time_ns()
    for i in r
        s += SHAPE == "atset" ? Base.invokelatest(hs, GW(1), Val(i)) : Base.invokelatest(h, mk(i))
    end
    return (time_ns() - t) / 1e6, s
end
calls(-20:-1) # (warm-up of the loop itself, at other types)
m1, s1 = calls(1:N)
m2, s2 = calls(1:N)
println("dispatchcost: ", WITH ? "with the library" : "no trait package", " ", SHAPE, " N=", N, ": first calls ",
        round(m1, digits = 1), " ms; again ", round(m2, digits = 1), " ms; ", s1 + s2)
