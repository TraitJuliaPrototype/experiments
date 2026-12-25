# cycle.jl: why deep code of an inference cycle ends although each of its own calls finds what it found (finding 1002). Under --compile-by-facts=all the load of FilePathsBase adds
# write(::FileBuffer, ::String). It ends the plain code of `#show_sym#…(::Bool, ::typeof(show_sym), ::IO, ::Symbol)`. The code by facts of `show_sym` names that member of its
# cycle by the instance alone, not by its code, so it ends too.
const C = Base.Compiler
d(c) = "$(c.flags & 0x10 != 0 ? "deep" : "-   ") $(c.flags & 0x20 != 0 ? "facts" : "plain") $(c.max_world == typemax(UInt) ? "holds" : "ended") $(first(string(C.get_ci_mi(c).specTypes),110))"
chain(mi) = (r = Any[]; c = isdefined(mi, :cache) ? mi.cache : nothing; while c !== nothing; push!(r, c); c = isdefined(c, :next) ? c.next : nothing; end; r)
S = only(mi for m in methods(Base.show_sym) for mi in Base.specializations(m) if mi.specTypes == Tuple{typeof(Base.show_sym), IO, Symbol})
B = only(unique(e for c in chain(S) for e in c.edges if e isa Core.MethodInstance))
before = Any[chain(S); chain(B)]; foreach(c -> println("before  ", d(c)), before)
using FilePathsBase
foreach(c -> println("after   ", d(c)), before)
W = Base.get_world_counter()
for c in before; c.flags & 0x10 == 0 && continue; println("the calls of ", d(c))
    for (sig, item) in C.ForwardToBackedgeIterator(c.edges); T = sig === nothing ? (item isa Core.MethodInstance ? item.specTypes : nothing) : sig isa C.CallSigBackedge ? sig.sig : sig; T isa Type || continue
        ms = Base._methods_by_ftype(T, 50, W); println("     ", C.is_fact_sig(T) ? "fact    " : "NO FACT ", first(string(T), 120), "  its methods now: ", ms === nothing ? "many" : length(ms), ms !== nothing && any(m -> m.method.module === FilePathsBase, ms) ? "  ONE IS NEW" : ""); end; end
