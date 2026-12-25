# selfedge.jl: a method that calls its own function at its own instance's signature, beside other methods (as Base.isdir(path...) = isdir(stat(path...))).
# The recursion's edge names the Method, which no reader keeps (Julia's rule: `ForwardToBackedgeIterator`): a method added later does not end the
# instance in its session, although its type is then too narrow; the validation at a load does end it. The flag 0x10 (deep) is set on it under this build's rule.
struct St; m::Int; end; struct De; m::Int; end; struct P; end
g(s::St) = s.m == 1; g(d::De) = d.m == 1; g(p...) = g(wr(p...))
@noinline wr(p...) = Base.inferencebarrier(p[1] isa Int ? St(p[1]) : P())
show_g() = for mi in Base.specializations(which(g, Tuple{Any})); c = isdefined(mi, :cache) ? mi.cache : nothing
    while c !== nothing; println("  ", mi.specTypes, " flags ", string(c.flags, base=16), c.max_world == typemax(UInt) ? " holds " : " ended ", c.rettype, " ", [e isa Core.CodeInstance ? "CI" : e isa Type ? e : e isa Int ? e : e isa Method ? "Method" : typeof(e) for e in c.edges]); c = isdefined(c, :next) ? c.next : nothing; end; end
g(1); Base.infer_return_type(g, (Any,)); precompile(g, (Any,)); show_g(); g(p::P) = "a string"; println("after g(::P) = \"a string\""); show_g()
