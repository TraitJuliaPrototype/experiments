# t561 (E-932): what inference knows of a value known only by a set once it went through a tuple, an iteration, a vararg: the result, and the calls left to run time.
using TraitWorld
module M; using TraitWorld; @trait Q begin; op(x::Self)::Int; end; struct A; end; op(::A) = 1; struct A2; end; op(::A2) = 2; @implement Q A; @implement Q A2; struct R; q::Q; end
@noinline h(xs...) = xs[1]; s(r) = h(r.q, 2); @noinline h2(xs...) = op(xs[1]); s2(r) = h2(r.q, 2)
w(r) = tuple(r.q, 1); it(v::Vector{Q}, i::Int) = iterate(v, i); tot(v::Vector{Q}) = (s = 0; for x in v; s += op(x); end; s)
p(r) = Pair(r.q, 1)[1]; z(v::Vector{Q}) = (s = 0; for (i, x) in enumerate(v); s += op(x); end; s); m(v::Vector{Q}) = map(op, v); zz(v::Vector{Q}) = (s = 0; for (a, b) in zip(v, v); s += op(a) + op(b); end; s)
sp(r) = h((r.q, 1)...); ty(r) = r.q isa Type; end
R = M.R; V = Vector{M.Q}
for (f, T) in ((M.s, (R,)), (M.s2, (R,)), (M.w, (R,)), (M.it, (V, Int)), (M.tot, (V,)), (M.p, (R,)), (M.z, (V,)), (M.m, (V,)), (M.zz, (V,)), (M.sp, (R,)), (M.ty, (R,)))
 ci, rt = Base.code_typed(f, T)[1]; dyn = count(s -> Meta.isexpr(s, :call) && !(Base.Compiler.widenconst(Base.Compiler.argextype(s.args[1], ci, Base.Compiler.VarState[])) <: Union{Core.Builtin,Core.IntrinsicFunction}), ci.code)
 println(rpad(f, 6), " -> ", rt, "   ", length(ci.code), " statements, dynamic ", dyn); end
