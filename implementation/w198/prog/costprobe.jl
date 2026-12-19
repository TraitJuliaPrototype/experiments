# w198 (W-198, E-640): what the member check at a set of Base's whose contract is the declared signatures that name it
# costs: the walk that finds the declared functions (`_declared_functions`, a walk of every method) and one member's
# check (`_declared_set_problems`), each after a first call, the median of 20 calls. Lines `cost: …`.
using TraitWorld
const TW = TraitWorld
med(f) = (f(); ts = Float64[]; for _ in 1:20; t = time_ns(); f(); push!(ts, (time_ns() - t) / 1e6); end; sort!(ts)[10])
println("cost: methods in the table: ", (n = Ref(0); Base.visit(m -> (n[] += 1), Core.methodtable); n[]))
println("cost: declared functions: ", length(TW._declared_functions()))
println("cost: _declared_functions() ms: ", round(med(() -> TW._declared_functions()); digits = 2))
if isdefined(TW, :_declared_set_problems)
    println("cost: _declared_set_problems(Equatable, Rational{Int}) ms: ", round(med(() -> TW._declared_set_problems(Base.Equatable, Rational{Int})); digits = 2))
end
