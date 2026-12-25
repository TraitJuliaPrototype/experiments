# relating.jl: the methods that relate two arguments by a variable: today's index (the variable itself types an argument) and the
# rule's (the variable at any place where a member counts), with the functions, their methods and instances.
using TraitWorld
walk(t, v, inv, r) = t isa TypeVar ? (t === v && (r[inv ? 1 : 2] += 1)) : t isa UnionAll ? (t.var === v && return; walk(t.var.ub, v, inv, r); walk(t.var.lb, v, inv, r); walk(t.body, v, inv, r)) :
    t isa Union ? (walk(t.a, v, inv, r); walk(t.b, v, inv, r)) : t isa Core.TypeofVararg ? (isdefined(t, :T) && walk(t.T, v, inv, r)) :
    t isa DataType ? foreach(p -> walk(p, v, inv || !(t <: Tuple), r), t.parameters) : nothing
function relates(sig)
    vs = TypeVar[]; s = sig; while s isa UnionAll; push!(vs, s.var); s = s.body; end
    any(vs) do v; r = [0, 0]; walk(s, v, false, r); for w in vs; w === v || (walk(w.ub, v, false, r); walk(w.lb, v, false, r)); end; r[2] > 0 && sum(r) > 1; end
end
ms = Method[]; Base.visit(m -> (push!(ms, m); true), Core.methodtable)
top(sig) = (vs = TypeVar[]; s = sig; while s isa UnionAll; push!(vs, s.var); s = s.body; end; s isa DataType && any(v -> any(p -> p === v || (p isa Core.TypeofVararg && isdefined(p, :T) && p.T === v), s.parameters) && any(p -> !(p === v || (p isa Core.TypeofVararg && isdefined(p, :T) && p.T === v)) && Base.has_typevar(p, v), s.parameters), vs))
rel = filter(m -> relates(m.sig), ms); old = filter(m -> top(m.sig), ms)
F(m) = Base.unwrap_unionall(Base.unwrap_unionall(m.sig).parameters[1]); nm(f) = f isa DataType ? f.name : f
fs = Dict{Any,Int}(); for m in rel; fs[nm(F(m))] = get(fs, nm(F(m)), 0) + 1; end
println("methods ", length(ms), ", relating by today's index ", length(old), ", by the rule ", length(rel), ", functions ", length(fs))
nin = filter(m -> haskey(fs, nm(F(m))), ms); inst(m) = count(_ -> true, Base.specializations(m)); println("methods of those functions ", length(nin), ", instances ", sum(inst, nin))
c = Dict{Any,Vector{Int}}(); for m in nin; x = get!(c, nm(F(m)), [0, 0]); x[1] += 1; x[2] += inst(m); end
for (f, x) in first(sort!(collect(c), by = p -> -p[2][1]), 14); println("  ", f, ": relating ", fs[f], ", methods ", x[1], ", instances ", x[2]); end
println("relating constructors:"); foreach(m -> println("  ", m.sig), first(filter(m -> nm(F(m)) === Type.body.name || F(m) isa TypeVar, rel), 40))
println("in today's index and not by the rule: ", length(setdiff(old, rel))); foreach(m -> println("  ", m.sig), first(setdiff(old, rel), 5))
