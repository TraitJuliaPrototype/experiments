# A function called for its effect (740), the probes: at `Callable{A, Nothing}` the result is dropped, by the signature
# that settles the call and not by the type a use narrowed it to. The same code in a plain module and in a trait module
# (compiled by facts). In a closed build: effect_build.jl.
#     julia --project=<TraitWorld> effect.jl
using TraitWorld
const DEFS = quote
const CN = Callable{Tuple{Vector{Float64}}, Nothing}
const CU = Callable{Tuple{Vector{Float64}}, Union{Nothing, Int}}
const CA = Callable{Tuple{Vector{Float64}}, Any}
t(g) = try repr(g()) catch e; first(sprint(showerror, e), 110) end
f!(v) = (v[1] = 2v[1]; v)
str(v) = "a"
bad(v) = error("its own")
v() = [1.0]
apply1(h, x) = h(x)
@noinline lvl2(h, x) = apply1(h, x)
ends(h, x) = (h(x); 3)
val(h, x) = (r = h(x); r === nothing ? 1 : 2)
narrow(h, x) = (r = h(x); r isa Int && error("an Int"); r)
spl(h, xs) = h(xs...)
tup(h, x) = (h(x), 1)
box(f) = Dynamic{CN}(f)
struct Held; h::CN; end
struct HeldU; h::CU; end
function run(io)
    P(n, g) = println(io, rpad(n, 34), t(g))
    P("a box", () -> box(f!)(v()))
    fs = CN[f!]; us = Union{Vector{CN}, Vector{CU}}[fs]
    P("a vector's element", () -> fs[1](v()))
    P("  its value", () -> val(fs[1], v()))
    P("a field", () -> Held(f!).h(v()))
    P("passed on", () -> apply1(fs[1], v()))
    P("passed on twice", () -> lvl2(fs[1], v()))
    P("passed on, result unused", () -> ends(fs[1], v()))
    P("a splat", () -> spl(fs[1], (v(),)))
    P("a splat of a vector", () -> spl(fs[1], [v()]))
    P("a union's split", () -> (h = us[1][1]; h(v())))
    P("in a tuple", () -> tup(fs[1], v()))
    g = CU[f!, x -> nothing, str, x -> 1]
    P("Union{Nothing, Int}: a vector", () -> g[1](v()))
    P("Union{Nothing, Int}: nothing", () -> g[2](v()))
    P("Union{Nothing, Int}: a String", () -> g[3](v()))
    P("Union{Nothing, Int}: narrowed", () -> narrow(g[3], v()))
    P("  read in a field, narrowed", () -> (r = HeldU(str).h(v()); r isa Int && error("an Int"); r))
    m = All{CA, CN}[str]
    P("Any and Nothing", () -> m[1](v()))
    P("  passed on", () -> apply1(m[1], v()))
    n = All{CN, CU}[str]
    P("Nothing and Union{Nothing, Int}", () -> n[1](v()))
    e = CN[bad]
    P("raises itself", () -> e[1](v()))
    P("  passed on", () -> apply1(e[1], v()))
    P("outside A", () -> Base.inferencebarrier(fs[1])([1]))
    P("outside A, seen", () -> fs[1]([1]))
end
end
module Plain
using TraitWorld
end
module Traits
using TraitWorld
@trait_module
end
Core.eval(Plain, DEFS); Core.eval(Traits, DEFS)
println("== plain module"); Base.invokelatest(Plain.run, stdout)
println("== trait module"); Base.invokelatest(Traits.run, stdout)
