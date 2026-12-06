# Review 2, probe P1: is a serving method's own instance ended when the dispatch to it changes?
# No library. julia-next, plain code. Each case: a cached, valid instance of the method that serves
# the call; then an event that changes which method serves the call; then the instance's worlds.
const CC = Base.Compiler
show_ci(label, mi) = begin
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    n = 0
    while ci isa Core.CodeInstance
        n += 1
        println("  ", label, ": CI#", n, " owner=", ci.owner, " flags=0x", string(ci.flags, base = 16),
                " worlds=", Int(ci.min_world), ":", ci.max_world == typemax(UInt) ? "inf" : string(Int(ci.max_world)),
                " rettype=", ci.rettype)
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
    n == 0 && println("  ", label, ": no instance")
end
inst(f, tt) = (m = which(f, tt); Base.specialize_method(m, Tuple{typeof(f), tt.parameters...}, Core.svec()))

println("world ", Int(Base.get_world_counter()))
# (a) a more specific method of the operation, at the member
struct Sa end
sza(x) = 1
println("a: infer ", Base.infer_return_type(sza, Tuple{Sa}))
mia = inst(sza, Tuple{Sa})
show_ci("a before", mia)
sza(::Sa) = "one"
show_ci("a after sza(::Sa) = \"one\"", mia)
println("  a: sza(Sa()) = ", repr(sza(Sa())), "  infer now: ", Base.infer_return_type(sza, Tuple{Sa}))

# (b) the serving method redefined at its own signature
struct Sb end
szb(s::Sb) = 1
println("b: infer ", Base.infer_return_type(szb, Tuple{Sb}))
mib = inst(szb, Tuple{Sb})
show_ci("b before", mib)
szb(s::Sb) = "one"
show_ci("b after the redefinition (the old method's instance)", mib)
println("  b: szb(Sb()) = ", repr(szb(Sb())), "  infer now: ", Base.infer_return_type(szb, Tuple{Sb}))

# (c) the serving method deleted; a wider method takes the call
struct Sc end
szc(x) = "any"
szc(s::Sc) = 1
println("c: infer ", Base.infer_return_type(szc, Tuple{Sc}))
mic = inst(szc, Tuple{Sc})
show_ci("c before", mic)
Base.delete_method(which(szc, Tuple{Sc}))
show_ci("c after delete_method (the deleted method's instance)", mic)
println("  c: szc(Sc()) = ", repr(szc(Sc())), "  infer now: ", Base.infer_return_type(szc, Tuple{Sc}))

# (d) control: a method below the body (the first review's A1): the instance is ended
struct Sd end
helperd(x) = 1
szd(s::Sd) = helperd(s)
println("d: infer ", Base.infer_return_type(szd, Tuple{Sd}))
mid = inst(szd, Tuple{Sd})
show_ci("d before", mid)
helperd(::Sd) = "one"
show_ci("d after helperd(::Sd) = \"one\"", mid)
