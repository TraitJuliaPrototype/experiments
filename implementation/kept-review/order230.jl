# order230.jl: finding 954, found by sweep.jl (seed 230) and reduced: what the instance x2(Int, Int) is inferred to, by the function the question enters at; and two entries that differ in it
using TraitWorld
const TW = TraitWorld; const CC = Core.Compiler
get(ENV, "PATCH", "") == "1" && include(joinpath(@__DIR__, "fix951.jl"))
get(ENV, "ENDS", "") == "1" && Core.eval(TW, :(_reached_codes(keep::CC.ClosedCheck, mi::Core.MethodInstance, world::UInt, interp::CC.AbstractInterpreter) = _reached_codes(keep, mi, world, nothing)))
x1(t, n::Int) = n == 0 ? string(n) : @noinline x3(t, n - 1)
x2(t, n::Int) = n == 0 ? 1.0 : x4(t, 0)
x3(t, n::Int) = n == 0 ? n : length(string(x4(t, n - 1)))
x4(t, n::Int) = n == 0 ? 1 : (v = Vector{CC.return_type(x9, Tuple{Tuple{Int}, Int})}(undef, n); isempty(v) ? x7(t, n - 1) : v[1])
x7(t, n::Int) = n == 0 ? string(n) : @inline x2(1, n - 1)
x9(t, n::Int) = n == 0 ? 1 : x3(t, n - 1)
take(x) = 1; take(x::String) = Base.inferencebarrier(1) + 1        # (refused where the answer can be a String)
fs = [x1, x2, x3, x4, x7, x9]
for (i, f) in enumerate(fs); @eval $(Symbol(:e, i))(args::Vector{String}) = (n = length(args); $f(n, n); println(Core.stdout, take(x2(length(args), length(args)))); 0); end
es = [e1, e2, e3, e4, e5, e6]
type() = (mi = Base.method_instance(x2, (Int, Int)); ci = mi.cache; out = Any[]; while true; ci.owner === nothing || ci.max_world != typemax(UInt) || push!(out, ci.rettype); isdefined(ci, :next) || break; ci = ci.next; end; out)
says(e) = Base.invokelatest() do; r = fully_typed(e, (Vector{String},)); string(isfullytyped(r) ? "yes" : "no", " ", type()); end
STAGE = isdefined(TW, :_KEEP_CHECKS)
none(e) = (TW._drop_kept_checks!(); STAGE && (TW._KEEP_CHECKS[] = false); s = says(e); TW._drop_kept_checks!(); STAGE && (TW._KEEP_CHECKS[] = true); s)
for i in 1:6
    alone = none(es[i]); println(fs[i], " first, from nothing: ", alone)
    for j in 1:6; none(es[j]); says(es[j]); s = says(es[i]); s == alone || println("     after ", fs[j], j == i ? " (the same question again): " : ": ", s); end
end
flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)
