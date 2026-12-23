# w352b-review (E-814), one task: 393 by other ways of reflection and other ways to run the code. Each case: a new constant
# that rests on the failing member, noted by <by>, then run by <run> with no compile of its own between where the way allows.
# Rule: it raises, at the first run and at the next.
using RP
using RP: FW, nsp
using InteractiveUtils
@noinline c(v::Val{k}) where {k} = nsp(FW(v))
c2(v) = c(v)                                  # a caller that folds it
by = [:return_types => k -> Base.return_types(c, (Val{k},)), :code_typed => k -> code_typed(c, (Val{k},)),
      :infer_return_type => k -> Base.infer_return_type(c, (Val{k},)), :effects => k -> Base.infer_effects(c, (Val{k},)),
      :caller => k -> Base.return_types(c2, (Val{k},)), :llvm => k -> code_llvm(devnull, c, (Val{k},)),
      :precompile => k -> precompile(c, (Val{k},)), :spawned => k -> fetch(Threads.@spawn Base.return_types(c, (Val{k},)))]
ocs = Base.Experimental.@opaque (v::Val) -> 0
run_ = [:call => k -> c(Val(k)), :latest => k -> Base.invokelatest(c, Val(k)), :caller => k -> c2(Val(k)),
        :invoke => k -> invoke(c, Tuple{Val{k}}, Val(k)), :map => k -> map(c, Any[Val(k)])[1],
        :ci => k -> (mi = Base.method_instance(c, (Val{k},)); isdefined(mi, :cache) ? invoke(c, mi.cache, Val(k)) : error("no code")),
        :cfunction => k -> (f = Core.eval(Main, :(@cfunction($c, Any, (Any,)))); ccall(f, Any, (Any,), Val(k))),
        :task => k -> fetch(Threads.@spawn c(Val(k)))]
bad = String[]; n = 0; odd = String[]
for (i, (bn, b)) in enumerate(by), (j, (rn, r)) in enumerate(run_)
    k = 1000i + j; b(k)
    for t in 1:2
        global n += 1
        try; v = r(k); push!(bad, "$bn/$rn#$t = $v"); catch e
            s = sprint(showerror, e); occursin("ImplementError", s) || occursin("cannot be a member", s) || push!(odd, "$bn/$rn#$t " * first(replace(s, '\n' => ' '), 80))
        end
    end
end
println("refl2: ", n, " runs, wrong ", length(bad), isempty(bad) ? "" : ": " * join(first(bad, 12), ", "), isempty(odd) ? "" : " | other errors $(length(odd)): " * join(first(odd, 3), ", "))
