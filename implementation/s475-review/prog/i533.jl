using TraitWorld
abstract type AV end; struct AN <: AV end; struct AM <: AV end; struct GW end
@trait Gro; @implement Gro AM; @implement Gro GW
f(x::Core.All{AV,Gro}) = 1; f(x::AV) = 4
u(x) = f(x); uw(r::Ref{Any}) = f(r[]); ua(r::Ref{AV}) = f(r[]); ud(r::Vector{Any}) = f(r[1])
println(("direct", f(AM()), f(AN())), (:u, u(AM())), (:uw, uw(Ref{Any}(AM())), uw(Ref{Any}(AN()))), (:ua, ua(Ref{AV}(AM())), ua(Ref{AV}(AN()))), (:ud, ud(Any[AM()])))
println(code_typed(uw, (Ref{Any},))); println(code_typed(uw, (Ref{Any},); optimize = false)); println(code_typed(ua, (Ref{AV},)))
foreach(println, Base._methods_by_ftype(Tuple{typeof(f),Any}, -1, Base.get_world_counter()))
isa1(r) = r[] isa Core.All{AV,Gro}
println(isa1(Ref{Any}(AM())), isa1(Ref{Any}(AN())), isa1(Ref{AV}(AM()))); println(code_typed(isa1, (Ref{Any},))); println(code_typed(isa1, (Ref{AV},)))
h(a, b) = Core.All{a,b}
println(code_typed(h, (DataType, DataType))); println(code_typed(h, (Any, Any)))
println(Base.return_types(h, (Type{AV}, Type{Gro})))
