# recursions.jl: which recursions through a plain function keep a call to dispatch, on any build; the calls it leaves are printed (finding 676). `depth` and `dep2` (`maximum` with no `init`) do on v1.13.2 too.
module P; isdefined(Core, :implements) && Core.eval(P, :(Base.Experimental.@compiler_options facts=true fully_typed=enforce))
struct Node; v::Int; kids::Vector{Node}; end
depth(t::Node) = isempty(t.kids) ? 1 : 1 + maximum(depth, t.kids)
h(t::Node) = t.v
one_(t::Node) = maximum(h, t.kids)
two(t::Node) = maximum(k -> maximum(h, k.kids; init = 0), t.kids)
dep2(t::Node)::Int = isempty(t.kids) ? 1 : 1 + maximum(dep2, t.kids)
dep3(t::Node) = 1 + maximum(dep3, t.kids; init = 0)
end
N = P.Node; t = N(1, [N(2, N[]), N(3, [N(4, N[])])])
for f in (P.one_, P.two, P.dep3, P.dep2, P.depth); println(f, " ", try f(t) catch e; first(sprint(showerror, e), 60) end, " ", Base.return_types(f, Tuple{N}))
 seen = Set(); go(m, d) = begin (m in seen || d > 9) && return; push!(seen, m); for (ci, r) in ((ci, r) for (ci, r) in Base.code_typed_by_type(m.specTypes)); for (s, ty) in zip(ci.code, ci.ssavaluetypes); s isa Expr && s.head === :call && !(Core.Compiler.singleton_type(Core.Compiler.argextype(s.args[1], ci, Core.Compiler.VarState[])) isa Union{Core.Builtin, Core.IntrinsicFunction}) && println("     dynamic in ", m.specTypes, ": ", s, " :: ", ty); s isa Expr && s.head === :invoke && go(s.args[1] isa Core.CodeInstance ? s.args[1].def : s.args[1], d + 1); end; end; end
 go(Base.method_instance(f, (N,)), 0)
end
