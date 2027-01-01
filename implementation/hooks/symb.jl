# Step 3: a right-hand side written as trait code, traced with Symbolics' numbers; each expression is then evaluated at
# numbers and held to the plain right-hand side. Also: a function Symbolics builds, handed to trait code.
include(joinpath(@__DIR__, "plain.jl"))
const TRAIT = isdefined(Base, :get_extension) && ARGS != ["plain"]
TRAIT && include(joinpath(@__DIR__, "trait.jl"))
using Symbolics
@variables k u
const AT = Dict(k => 0.7, u => 3.0)
val(ex) = Float64(Symbolics.value(substitute(ex, AT; fold = Val(true))))
const REF = prate(sat(0.7), 3.0)
const REFSIM = psimm(sat(0.7), 3.0, DT, 3)
function probe(name, f, ref)
    print("PROBE ", name, ": ")
    try
        ex = Base.invokelatest(f)
        v = Base.invokelatest(val, ex)
        println(isapprox(v, ref; rtol = 1e-12) ? "right " : "WRONG $v vs $ref ", first(string(ex), 120))
    catch e
        println("ERROR ", nameof(typeof(e)), ": ", join(Iterators.take(split(sprint(showerror, e), '\n'), 4), " / "))
    end
end
probe("plain, one call", () -> prate(PSat(k, 20.0), u), REF)
probe("plain, three steps of the simulation", () -> substitute(psimm(PSat(k, 20.0), u, DT, 3), Dict()), REFSIM)
if TRAIT
    probe("trait code, known member", () -> Kinetics.rate(Sat(k, 20.0), u), REF)
    probe("trait code, boxed member", () -> Kinetics.rate(Dynamic{Model{Num}}(Sat(k, 20.0)), u), REF)
    probe("trait code, wrapper", () -> Kinetics.rate(compiled_for(Sat(k, 20.0)), u), REF)
    probe("simulation, known member", () -> simulate(Sat(k, 20.0), u, DT, 3), REFSIM)
    probe("simulation, boxed member", () -> simulate(Dynamic{Model{Num}}(Sat(k, 20.0)), u, DT, 3), REFSIM)
    probe("simulation, Callable box", () -> simf(Dynamic{Callable{Tuple{Num}, Num}}(x -> -k * x / (1 + x / 20.0)), u, DT, 3), REFSIM)
    probe("Float64 contract, known member, given Num", () -> Kinetics.rate64(Sat64(0.7, 20.0), u), REF)
    probe("Float64 Callable, given Num", () -> simf64(x -> -0.7 * x, u, DT, 3), 0.0)
    # a function Symbolics builds (a generated function made at run time), handed to trait code
    ex = prate(PSat(k, 20.0), u)
    f = build_function(ex, u, k; expression = Val(false))
    g = x -> f(x, 0.7)
    for (name, h) in (("built function, called", () -> g(3.0)),)
        print("PROBE ", name, ": ")
        println(isapprox(Base.invokelatest(h), REF) ? "right" : "WRONG")
    end
    for (name, w) in (("built function through simf64 (boxed)", g), ("built function through simf64 (compiled_for)", compiled_for(g)))
        print("PROBE ", name, ": ")
        try
            v = simf64(w, 3.0, DT, 3)
            println(isapprox(v, REFSIM) ? "right" : "WRONG $v vs $REFSIM")
        catch e
            println("ERROR ", nameof(typeof(e)), ": ", join(Iterators.take(split(sprint(showerror, e), '\n'), 4), " / "))
        end
    end
end
