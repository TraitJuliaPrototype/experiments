using TraitWorld; const TW = TraitWorld; const B = TW.Bounds
module X
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(v::Vector{T})::Vector{T} where {T <: Comparable}
return sort(v)
end
end
module Lb; using TraitWorld; struct Sy; x::Int; end; Base.isless(a::Sy, b::Sy) = a.x < b.x; @implement Comparable Sy; end
println(X.g([Lb.Sy(2), Lb.Sy(1)])); flush(stdout)
t = @elapsed a = Base.invokelatest(B.ask_build, Tuple{typeof(X.g), Vector{Lb.Sy}}, Base.get_world_counter(), TW._build_base()); println("ask ", a.state, " ", first(a.why, 200), " ", t); flush(stdout)
t = @elapsed r = builds_ahead(X); println("ahead ", [e.state for e in r.entries], " ", t)
