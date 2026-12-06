# Review 2, probe P2: R0's instance made by hand. A method compiled by facts; its top frame inferred by the
# plain native interpreter and cached under Julia's own owner with the plain policy's bit (what R0 keeps).
# Then: what runs, what a plain caller's inference reads, what the entry `typeinf_ext` returns, what a
# definition ends, what the image builder's tests say.
const CC = Base.Compiler
function chain(label, mi)
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    n = 0
    while ci isa Core.CodeInstance
        n += 1
        println("  ", label, ": CI#", n, " owner=", repr(ci.owner), " flags=0x", string(ci.flags, base = 16),
                " facts=", (ci.flags & 0x20) != 0, " invoke=", ci.invoke != C_NULL,
                " worlds=", Int(ci.min_world), ":", ci.max_world == typemax(UInt) ? "inf" : string(Int(ci.max_world)),
                " rettype=", ci.rettype, " nedges=", length(ci.edges))
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
    n == 0 && println("  ", label, ": no instance")
end
function plain_ci(mi)
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci isa Core.CodeInstance
        ci.owner === nothing && (ci.flags & 0x20) == 0 && return ci
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
    return nothing
end

module Lib2
inner(x::Int) = x
inner(x::Float64) = 1
end
module TM
Base.Experimental.@compiler_options facts=true
import ..Lib2
struct T4; v::Vector{Any}; end
sz4(t::T4) = Lib2.inner(t.v[1])
end
plaincaller(t) = TM.sz4(t)

m = which(TM.sz4, Tuple{TM.T4})
mi = Base.specialize_method(m, Tuple{typeof(TM.sz4), TM.T4}, Core.svec())
println("method policy (1 = facts): ", ccall(:jl_method_policy, Cint, (Any,), m))
chain("start", mi)

# 1. R0's instance: the plain native interpreter's top frame, cached
w = Base.get_world_counter()
interp = CC.NativeInterpreter(w; facts = false)
println("infers_other_policy(plain interp, mi) = ", CC.infers_other_policy(interp, mi))
ci0 = Base.invoke_in_typeinf_world(CC.typeinf_ext, interp, mi, CC.SOURCE_MODE_NOT_REQUIRED)
println("1. typeinf_ext(plain interp): ", typeof(ci0), ci0 isa Core.CodeInstance ? " flags=0x$(string(ci0.flags, base = 16)) rettype=$(ci0.rettype)" : "")
chain("after 1", mi)
pci = plain_ci(mi)
pci === nothing || println("  its edges: ", pci.edges)

# 2. what runs
println("2. TM.sz4(T4(Any[1])) = ", TM.sz4(TM.T4(Any[1])))
chain("after a call", mi)

# 3. what a plain caller's inference reads
println("3. infer plaincaller: ", Base.infer_return_type(plaincaller, Tuple{TM.T4}))
mic = Base.specialize_method(which(plaincaller, Tuple{TM.T4}), Tuple{typeof(plaincaller), TM.T4}, Core.svec())
cic = Base.invoke_in_typeinf_world(CC.typeinf_ext, CC.NativeInterpreter(Base.get_world_counter(); facts = false), mic, CC.SOURCE_MODE_NOT_REQUIRED)
for e in cic.edges
    e isa Core.CodeInstance && println("  plaincaller's edge: CI of ", e.def.def.name, " flags=0x", string(e.flags, base = 16), " facts=", (e.flags & 0x20) != 0, " rettype=", e.rettype, " is the plain instance: ", e === pci)
end
println("   Base.infer_return_type(TM.sz4, (T4,)) = ", Base.infer_return_type(TM.sz4, Tuple{TM.T4}))

# 4. the entry again: does typeinf_ext at the plain policy find the plain instance?
ci1 = Base.invoke_in_typeinf_world(CC.typeinf_ext, CC.NativeInterpreter(Base.get_world_counter(); facts = false), mi, CC.SOURCE_MODE_NOT_REQUIRED)
println("4. typeinf_ext(plain interp) again returns: flags=0x", string(ci1.flags, base = 16), " facts=", (ci1.flags & 0x20) != 0, " rettype=", ci1.rettype, "  is the plain instance: ", ci1 === pci)
println("   jl_rettype_inferred_policy(nothing, mi, w, w, 0 = plain) returns the plain instance: ",
        ccall(:jl_rettype_inferred_policy, Any, (Any, Any, UInt, UInt, Cint), nothing, mi, Base.get_world_counter(), Base.get_world_counter(), 0) === pci)

# 5. the image builder's tests
println("5. holds_plain_code(mi) = ", CC.holds_plain_code(mi, Base.get_world_counter()))
wl = Any[]
CC.enqueue_specialization!(false, wl, mi)
println("   enqueue_specialization!(all = false) queues the instance: ", mi in wl)

# 6. K1: a definition at the run-time site of the method's own code
@eval Lib2 inner(x::String) = "s"
chain("after Lib2.inner(::String) = \"s\"", mi)
println("6. TM.sz4(T4(Any[\"a\"])) = ", repr(TM.sz4(TM.T4(Any["a"]))))
