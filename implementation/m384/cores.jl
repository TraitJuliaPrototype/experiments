# A core's lists (ODECore, TableCore) after a load, then (as an inference at a method's own signature does) one instance per method of a type
# with no hash or with free variables; the walk after each, and the core's load time.
#     julia --project=env cores.jl ODECore ODECore      julia --project=env-tables cores.jl TraitTables TableCore
include("layout.jl")
using TraitWorld
Layout.walk("TraitWorld loaded")
const NAME = Symbol(ARGS[1])
t = @elapsed @eval using $NAME
const CORE = only(unique(filter(m -> nameof(m) === Symbol(ARGS[2]), map(m -> m.module, filter(m -> m isa Method, collect(Any, Base.MethodList(Core.methodtable).ms))))))
println(NAME, "'s load: ", round(1000t; digits = 1), " ms")
Base.invokelatest(Layout.walk, "$NAME loaded")
let n = 0
    for m in Base.MethodList(Core.methodtable).ms
        m.module === CORE && isdefined(m, :specializations) && m.specializations isa Core.SimpleVector || continue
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
