# Review 2, probe P8: a check instance that holds the dispatch edge. For each case of P1 a CodeInstance is made
# by hand on the serving method's instance, under an owner of its own (`:member_check`), whose edges are the
# serving instance's CodeInstance (as a caller's edge to a callee is), with its backedges stored
# (`codeinst_as_edge` makes such instances for constant propagation). Nothing runs it: the runtime's lookups
# take Julia's own owner only. Does Julia end it when the dispatch to the serving method changes?
const CC = Base.Compiler
inst(f, tt) = (m = which(f, tt); Base.specialize_method(m, Tuple{typeof(f), tt.parameters...}, Core.svec()))
function call_instance(mi)
    callee = mi.cache                        # the serving instance (Julia's own owner), valid
    edges = Core.svec(callee)
    w = Base.get_world_counter()
    ci = Core.CodeInstance(mi, :member_check, callee.rettype, Any, nothing, nothing, zero(Int32), UInt(w), typemax(UInt),
                           zero(UInt32), nothing, nothing, edges)
    Base.invoke_in_typeinf_world(CC.store_backedges, ci, edges)
    return ci
end
worlds(ci) = string(Int(ci.min_world), ":", ci.max_world == typemax(UInt) ? "inf" : string(Int(ci.max_world)))

struct Sa end
sza(x) = 1
Base.infer_return_type(sza, Tuple{Sa}); mia = inst(sza, Tuple{Sa}); ca = call_instance(mia)
print("a  a more specific method:        before ", worlds(ca))
sza(::Sa) = "one"
println("   after ", worlds(ca), "   the serving instance ", worlds(mia.cache))

struct Sb end
szb(s::Sb) = 1
Base.infer_return_type(szb, Tuple{Sb}); mib = inst(szb, Tuple{Sb}); cb = call_instance(mib)
print("b  redefined at its signature:    before ", worlds(cb))
szb(s::Sb) = "one"
println("   after ", worlds(cb), "   the serving instance ", worlds(mib.cache))

struct Sc end
szc(x) = "any"
szc(s::Sc) = 1
Base.infer_return_type(szc, Tuple{Sc}); mic = inst(szc, Tuple{Sc}); cc = call_instance(mic)
print("c  the serving method deleted:    before ", worlds(cc))
Base.delete_method(which(szc, Tuple{Sc}))
println("   after ", worlds(cc), "   the serving instance ", worlds(mic.cache))

struct Sd end
helperd(x) = 1
szd(s::Sd) = helperd(s)
Base.infer_return_type(szd, Tuple{Sd}); mid = inst(szd, Tuple{Sd}); cd = call_instance(mid)
print("d  a method below the body:       before ", worlds(cd))
helperd(::Sd) = "one"
println("   after ", worlds(cd), "   the serving instance ", worlds(mid.cache))

struct Se end
sze(s::Se) = 1
Base.infer_return_type(sze, Tuple{Se}); mie = inst(sze, Tuple{Se}); ce = call_instance(mie)
print("e  an unrelated method:           before ", worlds(ce))
sze(s::Int) = 2
println("   after ", worlds(ce), "   the serving instance ", worlds(mie.cache))
println("e  sze(Se()) = ", sze(Se()), " (the hand-made instance does not run: owner ", repr(ce.owner), ", in the cache chain: ", ccall(:jl_mi_cache_has_ci, Cint, (Any, Any), mie, ce) != 0, ")")
