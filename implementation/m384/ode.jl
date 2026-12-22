# ODECore's lists after a load, then (as an inference at a method's own signature does) one instance per method of a type
# with no hash or with free variables; the walk after each, and ODECore's load time.
#     julia --project=env ode.jl
include("layout.jl")
using TraitWorld
Layout.walk("TraitWorld loaded")
t = @elapsed using ODECore
println("ODECore's load: ", round(1000t; digits = 1), " ms")
Base.invokelatest(Layout.walk, "ODECore loaded")
let n = 0
    for m in Base.MethodList(Core.methodtable).ms
        m.module === ODECore && isdefined(m, :specializations) && m.specializations isa Core.SimpleVector || continue
        vs = TypeVar[]; T = m.sig
        while T isa UnionAll; push!(vs, T.var); T = T.body; end
        isempty(vs) || (Base.specialize_method(m, m.sig, Core.svec(vs...)); n += 1)
        # and one with a `Union` for the first argument that takes any type
        ps = collect(Any, Base.unwrap_unionall(m.sig).parameters); i = findfirst(==(Any), ps)
        i === nothing || !isempty(vs) || (ps[i] = Union{Int8,Symbol}; Base.specialize_method(m, Tuple{ps...}, Core.svec()); n += 1)
    end
    println(n, " instances made")
end
Base.invokelatest(Layout.walk, "after them")
