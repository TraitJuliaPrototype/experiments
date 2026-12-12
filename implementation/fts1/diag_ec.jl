# FT-S1 diagnosis: ODECore's enter_callbacks! shape through the dispatch test
using TraitWorld
module EM
struct EC{U,T,P}; end
f!(a::EC, b) = 0
f!(a::EC, b::Nothing) = 1
f!(a::EC, b::AbstractVector) = 2
f!(a::EC, b::Tuple) = 3
f!(a::EC{U,T,P}, b::EC{U,T,P}) where {U,T,P} = 4
end
const TW = TraitWorld
k1 = TW._fresh_number(); 
O1 = TW.Opaque{1}; O2 = TW.Opaque{2}; O3 = TW.Opaque{3}
tt = Tuple{typeof(EM.f!), EM.EC{O1, Float64, O2}, O3}
m0 = Base._methods_by_ftype(tt, 1, Base.get_world_counter())[1]
println("m0 ", m0.method.sig)
G = TW._generalize(tt); println("G ", G)
t, f = TW._dispatch_tests(tt, m0, Base.get_world_counter(), "here")
foreach(x -> println("test ", x), t); foreach(x -> println("fault ", x), f)
for mm in Base._methods_by_ftype(G, -1, Base.get_world_counter())
    env = ccall(:jl_type_intersection_with_env, Any, (Any, Any), mm.method.sig, G)
    b = env[2][end]
    println(mm.method.sig, " b=", b, " isa TypeVar ", b isa TypeVar, b isa TypeVar ? string(" lb=", b.lb, " ub=", b.ub, " ub isa ", typeof(b.ub)) : "")
end
for S in (AbstractVector, Tuple, AbstractDict, Integer)
    v = TW.StandInVar(3, "T", :open, Any, O3)
    println(S, " => ", TW._narrowed_standins(S, v))
end
println("EC => ", TW._narrowed_standins(EM.EC, TW.StandInVar(3, "T", :open, Any, O3)))
println("Pair => ", TW._narrowed_standins(Pair, TW.StandInVar(3, "T", :open, Any, O3)))
