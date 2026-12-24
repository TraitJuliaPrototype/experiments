# min.jl <case>: the smallest program (finding 661). No package: a module in fully typed mode, and `Q`, a plain module whose function calls what it is given (as `map`, `sum` and `^` do).
# Each case in a session of its own. JULIA: any build; on v1.13.2 the module is plain (the option does not exist there).
module Q; @noinline call(f, x) = f(x); end
module P
VERSION; isdefined(Core, :implements) && Core.eval(P, :(Base.Experimental.@compiler_options facts=true fully_typed=enforce))
import ..Q
f0(x) = x + 1
f1(x) = Q.call(f0, x)
f2(x) = Q.call(f1, x)
f3(x) = Q.call(f2, x)
f4(x) = Q.call(f3, x)
# through Base alone
s1(v) = sum(x -> x + 1, v); s2(vv) = sum(s1, vv); s3(vvv) = sum(s2, vvv)
# a recursion through a plain function
struct Node; v::Int; kids::Vector{Node}; end
total(t::Node)::Int = t.v + sum(total, t.kids; init = 0)
size1(t::Node)::Int = isempty(t.kids) ? 1 : 1 + Q.call(size1, t.kids[1])
end
using .P
const C = ARGS[1]; const t = P.Node(1, [P.Node(2, P.Node[]), P.Node(3, P.Node[])])
c1(x) = P.f1(x); c2(x) = P.f2(x); c3(x) = P.f3(x); c4(x) = P.f4(x); cs2(v) = P.s2(v); cs3(v) = P.s3(v); ct(t) = P.total(t); cz(t) = P.size1(t)
v2 = [[1, 2], [3]]; v3 = [v2, v2]
try_(f, a...) = try string("right ", Base.invokelatest(f, a...)) catch e; string("RAISES ", first(sprint(showerror, e), 90)) end
r = C == "f1 plain caller" ? try_(c1, 1) : C == "f2 plain caller" ? try_(c2, 1) : C == "f2 itself" ? try_(P.f2, 1) : C == "f2 itself first" ? (try_(P.f2, 1); try_(c2, 1)) :
    C == "f3 itself" ? try_(P.f3, 1) : C == "f3 inner first" ? (P.f1(1); try_(c3, 1)) : C == "f4 itself" ? try_(P.f4, 1) :
    C == "sum of sums, plain caller" ? try_(cs2, v2) : C == "sum of sums itself" ? try_(P.s2, v2) : C == "three sums, plain caller" ? try_(cs3, v3) : C == "three sums itself" ? try_(P.s3, v3) :
    C == "recursion by sum, plain caller" ? try_(ct, t) : C == "recursion by sum itself" ? try_(P.total, t) : C == "recursion, plain caller" ? try_(cz, t) : C == "recursion itself" ? try_(P.size1, t) : error("no case")
infer(f, T) = Base.return_types(f, Tuple{T})[1]
println(rpad(C, 32), " ", r, "   inferred afterwards: c2 ", infer(c2, Int), ", cs3 ", infer(cs3, typeof(v3)), ", total ", infer(P.total, P.Node))
