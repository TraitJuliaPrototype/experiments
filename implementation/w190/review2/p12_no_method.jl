# Review 2, addendum, probe P12: the third version's check instance (an instance of the call, one edge: the serving
# instance's CodeInstance) at the two states where no one method serves the call.
# (n) the serving method is deleted with no fallback, then a method serves the call again (traits §5.10: "The
#     method that serves it again is checked against the member's check"). With only the edge to the old serving
#     instance, what ends? With a method-table edge at the call's signature, what ends?
# (g) a method that makes the call ambiguous at the member: is the check instance ended, and what does the call infer?
const CC = Base.Compiler
inst(f, tt) = (m = which(f, tt); Base.specialize_method(m, Tuple{typeof(f), tt.parameters...}, Core.svec()))
function made(mi, rettype, edges)
    w = Base.get_world_counter()
    ci = Core.CodeInstance(mi, :member_check, rettype, Any, nothing, nothing, zero(Int32), UInt(w), typemax(UInt),
                           zero(UInt32), nothing, nothing, edges)
    Base.invoke_in_typeinf_world(CC.store_backedges, ci, edges)
    return ci
end
worlds(ci) = string(Int(ci.min_world), ":", ci.max_world == typemax(UInt) ? "inf" : string(Int(ci.max_world)))

# (n)
struct Sn end
szn(s::Sn) = 1
Base.infer_return_type(szn, Tuple{Sn}); min_ = inst(szn, Tuple{Sn})
c1 = made(min_, Int, Core.svec(min_.cache))
Base.delete_method(which(szn, Tuple{Sn}))
println("n  after the deletion (no method serves): the check instance ", worlds(c1), "   infer: ", Base.infer_return_type(szn, Tuple{Sn}))
# the plan's instance made again: "its one edge is the serving instance's CodeInstance" - there is none now.
# two candidates for the state "no method": no instance at all, or an instance with the table's edge at the signature
sig = Tuple{typeof(szn), Sn}
c2 = made(min_, Union{}, Core.svec(sig, Core.methodtable))
print("n  an instance with the table edge at the call's signature: before ", worlds(c2))
szn(s::Sn) = "again"
println("   after szn(::Sn) = \"again\": ", worlds(c2), "   (the old instance ", worlds(c1), ")   szn(Sn()) = ", repr(szn(Sn())))

# (g)
struct Sg end
szg(a::Sg, b) = 1
Base.infer_return_type(szg, Tuple{Sg, Int}); mig = inst(szg, Tuple{Sg, Int})
c3 = made(mig, Int, Core.svec(mig.cache))
print("g  before ", worlds(c3))
szg(a, b::Int) = "amb"
println("   after szg(a, b::Int) = \"amb\": ", worlds(c3), "   infer: ", Base.infer_return_type(szg, Tuple{Sg, Int}),
        "   methods at the call: ", length(Base._methods_by_ftype(Tuple{typeof(szg), Sg, Int}, -1, Base.get_world_counter())),
        "   Union{} <: Int: ", Union{} <: Int)
try
    szg(Sg(), 1)
catch e
    println("g  szg(Sg(), 1) raises ", typeof(e))
end
