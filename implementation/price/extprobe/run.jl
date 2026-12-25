# the answer of EA's kept code after the extension is loaded: 2 where dispatch is followed, 1 is stale
using EA, EB
ci = Base.specialize_method(only(methods(EA.g)), Tuple{typeof(EA.g), EA.T}, Core.svec()).cache
println("ext loaded: ", Base.get_extension(EB, :EBEAExt) !== nothing, "; g(T()) = ", Base.invokelatest(EA.g, EA.T()), ", f(T()) = ", Base.invokelatest(EB.f, EA.T()))
