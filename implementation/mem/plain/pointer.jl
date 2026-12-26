# plain Julia (v1.13.2) crashes here too: README section 14 (finding 972). Run with `ulimit -c 0`, or it leaves a core file.
abstract type Animal end
mutable struct Big{T} <: Animal; x::T; end
struct Dog <: Animal; n::Int; end
loud(d::Dog) = d.n; loud(d::Big) = 71
@noinline back(p::Ptr{Cvoid}) = loud(unsafe_pointer_to_objref(p)::Animal)
run_(n::Int) = (b = Big(n); GC.@preserve b back(pointer_from_objref(b)))
println(run_(0))
