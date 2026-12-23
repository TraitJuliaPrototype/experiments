# The review of m368 (E-853): small cases of what dispatch.jl found, each function used once.
#   a line: the case, what a dynamic call gives, what a compiled caller gives, what the rules say
using TraitWorld
include(joinpath(@__DIR__, "oracle.jl")); using .Oracle; include(joinpath(@__DIR__, "defs.jl"))
out(f, a...) = try Base.invokelatest(f, a...) catch e; e isa MethodError ? :ME : nameof(typeof(e)) end
ev(s) = Core.eval(Main, Meta.parseall(s)); ev1(s) = Core.eval(Main, Meta.parse(s))
const k = Ref(0)
# defs: the methods of F; call: the argument expressions; at: "" a caller compiled at the types, else a tuple of wide types;
# before: calls the compiled caller makes first; then `later`, an event, before the last calls
function case(name, defs, call, want; at = "", later = "", first = true)
    F = "s$(k[] += 1)"; ev(replace(defs, r"\bF\b" => F)); n = length(ev1("($call,)")); xs = join(["x$i" for i in 1:n], ",")
    ev(isempty(at) ? "$(F)c($xs) = $F($xs)" : "$(F)c($xs) = $F($(join(["x$i[]" for i in 1:n], ",")))")
    as() = isempty(at) ? ev1("($call,)") : Tuple(Base.invokelatest(Base.RefValue{t}, x) for (t, x) in zip(ev1("($at,)"), ev1("($call,)")))
    f() = ev1(F); b = isempty(later) || !first ? "" : " before: $(out(ev1("$(F)c"), as()...))"; isempty(later) || ev(replace(later, r"\bF\b" => F))
    c = out(ev1("$(F)c"), as()...); d = out(f(), ev1("($call,)")...); c2 = out(ev1("$(F)c"), as()...)
    println(rpad(name, 34), " dynamic ", rpad(d, 3), " compiled ", rpad(c, 3), c2 == c ? "" : " then $c2", " want ", rpad(want, 3), b, c == want == d ? "" : "   <<<")
end
only_ = get(ARGS, 1, "")
include(joinpath(@__DIR__, "small_cases.jl"))
