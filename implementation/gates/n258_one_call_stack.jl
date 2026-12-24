# Gate for compiler §2.4 (finding 661): inference crosses between the policies on one call stack. A callee is inferred
# under its own policy as a frame of the caller's inference, so
# (1) what code is inferred to does not depend on how deep, or from where, it was reached first: fully typed code that
#     goes through plain functions (`sum`, `map`, a plain package's) any number of times is typed from every caller;
# (2) a recursion through a plain function is a cycle, converged as Julia converges one;
# (3) a recursion whose argument types grow through both policies ends, as Julia limits it;
# (4) a call left to run time below a crossing, in a cycle too, is still the caller's fault;
# (5) an instance with code of both policies in one cycle runs right, and each code ends when what it rests on changes.
# Before, the inferences of the other policy were nested to a bound of four, past which a call was unknown, and the
# answer kept: (1) and (2) raised here.
module Q258
@noinline call(f, x) = f(x)
@noinline call(f, x, n) = f(x, n)
end
module P258
Base.Experimental.@compiler_options facts=true fully_typed=enforce
import ..Q258
f0(x) = x + 1
for i in 1:12; @eval $(Symbol(:f, i))(x) = Q258.call($(Symbol(:f, i - 1)), x); end
s1(v) = sum(x -> x + 1, v); s2(vv) = sum(s1, vv); s3(vvv) = sum(s2, vvv)
struct Node; v::Int; kids::Vector{Node}; end
total(t::Node)::Int = t.v + sum(total, t.kids; init = 0)      # the recursion through Base's `sum`
depth(t::Node) = isempty(t.kids) ? 1 : 1 + maximum(depth, t.kids; init = 0)
even(n) = n == 0 ? true : Q258.call(odd, n - 1)               # two methods, each reached through a plain one
odd(n) = n == 0 ? false : Q258.call(even, n - 1)
const BOX = Ref{Any}(1)
bad(t::Node)::Int = t.v + sum(bad, t.kids; init = 0) + (BOX[] + 1)::Int   # a call left to run time, in the cycle
end
module G258      # by facts, in no mode: a recursion whose argument grows, through a plain function
Base.Experimental.@compiler_options facts=true
import ..Q258
grow(x, n) = n == 0 ? 0 : 1 + Q258.call(grow, (x,), n - 1)
end
module B258      # a boundary: code of the policy that reaches it. Its plain code folds `h`, its code by facts leaves `h` to run time
h(x) = 1
const BOX = Ref{Any}(1)
@eval step(f, n) = $(Expr(:block, Expr(:meta, :facts_boundary), :(n <= 0 ? 0 : h(BOX[]) + f(n - 1))))
end
module PB258     # one recursion: `t` by facts and the plain `k` both call `step(k, …)`, and `k` calls `t`
Base.Experimental.@compiler_options facts=true
import ..B258
function k end
t(n) = n <= 0 ? 0 : B258.step(k, n - 1)
end
PB258.k(n) = n <= 0 ? 0 : isodd(n) ? B258.step(PB258.k, n - 1) : PB258.t(n - 1)      # (a method of Main's, so plain)

# (1) first from a plain caller, the deepest first
deep(x) = P258.f12(x); mid(x) = P258.f2(x); sums(v) = P258.s3(v)
v2 = [[1, 2], [3]]; v3 = [v2, v2]
@assert deep(1) == 2 "twelve crossings, from a plain caller"
@assert mid(1) == 2 && P258.f7(1) == 2 "what lies below is kept typed"
@assert sums(v3) == 18 "a sum of sums of sums"
@assert Base.return_types(deep, Tuple{Int}) == Any[Int] && Base.return_types(sums, Tuple{typeof(v3)}) == Any[Int] "typed from the caller"
# (2)
t = P258.Node(1, [P258.Node(2, P258.Node[]), P258.Node(3, [P258.Node(4, P258.Node[])])])
walk(t) = P258.total(t) + P258.depth(t)
@assert walk(t) == 13 "a recursion through `sum` and `maximum`"
@assert P258.even(10) && !P258.odd(10) "a recursion of two methods through a plain one"
@assert Base.return_types(P258.depth, Tuple{P258.Node}) == Any[Int] && Base.return_types(P258.even, Tuple{Int}) == Any[Bool] "typed"
# (3)
@assert G258.grow(1, 5) == 5 "argument types that grow through both policies"
# (4)
@assert try P258.bad(t); false catch e; occursin("not fully typed", sprint(showerror, e)) end "a run-time site in the cycle is a fault"
# (5)
precompile(PB258.t, (Int,))                                   # one inference, and nothing has run
policies(mi) = (s = Set{Bool}(); ci = isdefined(mi, :cache) ? mi.cache : nothing;
                while ci !== nothing; push!(s, Base.Compiler.ci_policy_facts(ci)); ci = isdefined(ci, :next) ? ci.next : nothing; end; s)
@assert policies(Base.method_instance(B258.step, (typeof(PB258.k), Int))) == Set([true, false]) "one instance has code of both policies"
count258(n, h) = n <= 0 ? 0 : (m = n - 1; m <= 0 ? 0 : h + countk258(m - 1, h))        # what `t` and `k` give, computed apart
countk258(n, h) = n <= 0 ? 0 : isodd(n) ? (n - 1 <= 0 ? 0 : h + countk258(n - 2, h)) : count258(n - 1, h)
right(h) = all(n -> PB258.t(n) == count258(n, h) && PB258.k(n) == countk258(n, h), 0:12)
@assert right(1) && count258(12, 1) > 3 "a boundary's code of both policies in one recursion"
B258.h(x::Int) = 100
@assert right(100) "no code of either policy keeps the old `h`"
println("n258: OK")
