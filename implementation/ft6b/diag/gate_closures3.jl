using Traits
struct CheckFailed70 <: Exception; T; end
const STARTED = Threads.Atomic{Bool}(false)
function hook70(@nospecialize(T), @nospecialize(X))
    if T === W70{Float64}
        STARTED[] = true
        sleep(1.0)                                   # a slow check, in progress
        throw(CheckFailed70(T))
    end
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook70)
@trait Sized70
struct W70{P}; x::P; end
sz70(w::W70) = 1
twice70(x::Sized70) = 2 * sz70(x)                    # a method at the set
@implement Sized70 W70{P} where {P}
use70(w) = twice70(w)
t1 = Threads.@spawn try use70(W70(1.0)) catch e; e end
for i in 1:300; STARTED[] && break; sleep(0.01); end
t2 = Threads.@spawn try use70(W70(1.0)) catch e; e end   # while the first task's check runs
r1, r2 = fetch(t1), fetch(t2)
print("RESULT ", r1 isa CheckFailed70, " ", r2 isa CheckFailed70, " ", repr(r2))

println()
println("world now ", Base.get_world_counter())
for (name, t) in (("t1", t1), ("t2", t2))
    f = t.code
    println(name, " ", typeof(f), " task world? ")
    mi = Base.method_instance(f, ())
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci !== nothing
        println("  ci ", pointer_from_objref(ci), " worlds ", ci.min_world, ":", ci.max_world, " rettype ", ci.rettype, " const ", isdefined(ci, :rettype_const) ? ci.rettype_const : "-", " edges ", [e isa Core.CodeInstance ? pointer_from_objref(e) : e for e in ci.edges])
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
end
for mi in Base.specializations(only(methods(use70)))
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci !== nothing
        println("use70 ", pointer_from_objref(ci), " ", mi.specTypes, " ci worlds ", ci.min_world, ":", ci.max_world, " rettype ", ci.rettype, " const ", isdefined(ci, :rettype_const) ? ci.rettype_const : "-", " owner ", ci.owner)
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
end
println("t2's edges, their edges:")
let mi = Base.method_instance(t2.code, ()), ci = mi.cache
    for e in ci.edges
        e isa Core.CodeInstance || continue
        println("  ", pointer_from_objref(e), " ", e.def, " worlds ", e.min_world, ":", e.max_world, " rettype ", e.rettype)
        for e2 in e.edges
            println("      ", e2 isa Core.CodeInstance ? (pointer_from_objref(e2), e2.def, e2.min_world, e2.max_world) : e2)
        end
    end
end
