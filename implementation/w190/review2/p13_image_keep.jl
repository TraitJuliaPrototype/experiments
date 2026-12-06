using CheckKeep
const K = CheckKeep
worlds(ci) = string(ci.min_world == typemax(UInt) ? "sentinel" : string(Int(ci.min_world)), ":", ci.max_world == typemax(UInt) ? "inf" : string(Int(ci.max_world)))
function check_ci(f, tt, m = which(f, tt))
    mi = Base.specialize_method(m, Tuple{typeof(f), tt.parameters...}, Core.svec())
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci isa Core.CodeInstance
        ci.owner === :member_check && return ci
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
    return nothing
end
desc(ci) = ci === nothing ? "none in the chain" : "worlds " * worlds(ci) * ", edge names " * string(typeof(ci.edges[1])) * " of " * string(ci.edges[1].def.def.name)
println("world at start ", Int(Base.get_world_counter()))
a1 = check_ci(K.sz, Tuple{K.S}); a2 = check_ci(K.sz2, Tuple{K.S}); b = check_ci(length, Tuple{BitVector}); c = K.HELD[1]
println("A1 after the load: ", desc(a1))
println("A2 after the load: ", desc(a2))
println("B  after the load: ", desc(b))
println("C  after the load: worlds ", worlds(c), "   (held by a global of the package, in no cache)")
@eval K helper(::S) = "one"
a1 === nothing || println("A1 after helper(::S) = \"one\":      worlds ", worlds(a1))
@eval K sz2(s::S) = "one"
a2 === nothing || println("A2 after sz2 redefined:            worlds ", worlds(a2))
@eval K szc(s::S) = "one"
println("C  after szc redefined:            worlds ", worlds(c))
