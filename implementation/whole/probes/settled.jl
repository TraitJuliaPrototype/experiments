# the package Settled, its image written and loaded (gate n294): what its code asks when it runs. exit 0 where all is right
using TraitWorld, Settled
asks(m) = ccall(:jl_method_asks_at_run, Cint, (Any,), m)
bad = 0; must(what, ok) = (ok || (global bad += 1); println(ok ? "right" : "WRONG", "\t", what))
const N = Ref(0); const HOOK = TraitWorld._fully_typed_hook
hook(site) = (N[] += 1; HOOK(site)); ccall(:jl_set_fully_typed_hook, Cvoid, (Any,), hook)
must("the package has an image", Base.pkgorigins[Base.PkgId(Settled)].cachepath !== nothing)
must("the mark stays", ccall(:jl_get_module_trait_options, Cint, (Any,), Settled) & 32 != 0)
must("its methods ask nothing", all(m -> asks(m) == 0, [methods(kinds); methods(Settled.told); methods(items)]))
must("its entry at an undeclared type runs", kinds(Any[1, "a", 1]) == 2)
mi = Base.method_instance(Settled.told, (Held,))
must("the member's code was compiled ahead", mi !== nothing && isdefined(mi, :cache))
must("it runs, where it raises too", Settled.told(Held(["x"])) == "x" && contains(Settled.told(Held(String[])), "BoundsError"))
must("no code of the image reached the mode's hook", N[] == 0)
Core.eval(Settled, :(later(v::Vector{T}) where {T} = length(Set{T}(v))))
must("a method defined in a session asks", asks(only(methods(Settled.later))) == 2)
must("and raises at an undeclared type", try Base.invokelatest(Settled.later, Any[1, 2]); false catch e; e isa TraitWorld.NotFullyTypedError end)
must("and runs at a declared one", Base.invokelatest(Settled.later, [1, 2, 1]) == 2)
exit(bad)
