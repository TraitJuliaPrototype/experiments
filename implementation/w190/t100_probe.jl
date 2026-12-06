# T-100 probe: which calls that a build refuses does fully typed mode's compiled check miss, now that `nodyncall`
# marks a call left to dispatch in a callee of either policy? Each case: does `@enforce_fully_typed` raise, and does
# `fully_typed` report?
using TraitWorld
module P                                   # plain code
h(x) = x + 1                               # one method: a call at Any resolves by plain inference
g(v::Vector{Any}) = h(v[1])
k(x) = length(x)                           # one method, its body a call left to dispatch
g2(v::Vector{Any}) = k(v[1])
struct Box; x::Any; end
g3(b::Box) = h(b.x)
@noinline hh(x) = x                        # one method, no call in it: a build compiles it at Any
g4(v::Vector{Any}) = hh(v[1])
end
module F
using TraitWorld
import ..P
@enforce_fully_typed f1(v::Vector{Any}) = P.g(v)
@enforce_fully_typed f2(v::Vector{Any}) = P.g2(v)
@enforce_fully_typed f3(b::P.Box) = P.g3(b)
@enforce_fully_typed f4(v::Vector{Any}) = P.g4(v)
end
for (f, a, T) in ((F.f1, Any[1], (Vector{Any},)), (F.f2, Any[[1]], (Vector{Any},)),
                  (F.f3, P.Box(1), (P.Box,)), (F.f4, Any[1], (Vector{Any},)))
    raised = try f(a); false catch e; e isa TraitWorld.NotFullyTypedError || rethrow(); true end
    r = fully_typed(f, T)
    println(nameof(f), ": raises ", raised, ", report fully typed ", isfullytyped(r), ", sites ", length(r.sites))
end
show(stdout, MIME"text/plain"(), fully_typed(F.f4, (Vector{Any},))); println()
let CC = Base.Compiler, w = Base.get_world_counter()
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(F.f4), Vector{Any}}, 1, w)))
    errors, parents = CC.closed_check(Any[mi], w, TraitWorld._build_base())
    for (warn, e) in errors
        println("closed_check: warn=", warn, " ", typeof(e), " ", hasproperty(e, :desc) ? e.desc : "", " in ", CC.get_ci_mi(e.codeinst))
    end
    isempty(errors) && println("closed_check: no errors")
end
