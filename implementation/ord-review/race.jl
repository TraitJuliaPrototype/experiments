# race.jl <rounds>: four tasks infer and run one cycle that holds both copies of a boundary's instance, each from another member; new instances each round (Val{i}).
# The boundary's body calls `h` at a value of no known type: its plain copy folds the call with an edge on `h`, its facts copy leaves it to run time. Then a method of `h` for Int comes:
# code by facts that inlined the plain copy under the facts copy's edge would keep the old answer.
module H; h(x) = 1; const BOX = Ref{Any}(1); end
module B; import ..H; @eval step(f, i, n) = ($(Expr(:meta, :facts_boundary)); n <= 0 ? 0 : H.h(H.BOX[]) + f(i, n - 1)); end
module T; Base.Experimental.@compiler_options facts = true
import ..B; function k end; t(i, n) = n <= 0 ? 0 : B.step(k, i, n - 1); end
T_t = T.t; k(i, n) = n <= 0 ? 0 : isodd(n) ? B.step(T.k, i, n - 1) : T.t(i, n - 1)
T.k(i, n) = k(i, n)                                                             # (a method of Main's, so plain)
const R_ = parse(Int, ARGS[1]); const bar = Threads.Atomic{Int}(0)
@noinline run1(w, v) = w == 1 ? T.t(v, 9) : w == 2 ? k(v, 9) : w == 3 ? B.step(T.k, v, 9) : T.k(v, 9)
exp0 = [Base.invokelatest(run1, w, Val(0)) for w in 1:4]; bad = Threads.Atomic{Int}(0)
Threads.@threads :static for w in 1:4
    for i in 1:R_; Threads.atomic_add!(bar, 1); while bar[] < 4i; GC.safepoint(); end
        x = run1(w, Val(i)); x == exp0[w] || Threads.atomic_add!(bad, 1); end
end
fl(ci) = (ci.flags & 0x20) != 0
both = count(1:R_) do i; mi = Base.method_instance(B.step, (typeof(T.k), Val{i}, Int)); mi === nothing && return false; s = Set{Bool}(); ci = isdefined(mi, :cache) ? mi.cache : nothing; while ci !== nothing; push!(s, fl(ci)); ci = isdefined(ci, :next) ? ci.next : nothing; end; length(s) == 2; end
H.h(x::Int) = 100
exp1 = [Base.invokelatest(run1, w, Val(R_ + 1)) for w in 1:4]
stale = [count(i -> Base.invokelatest(run1, w, Val(i)) != exp1[w], 1:R_) for w in 1:4]
println("rounds $R_, instances with code of both policies $both, wrong before $(bad[]), before $exp0, after $exp1, stale after the new method $stale")
