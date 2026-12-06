# T-100 probe, after `nodyncall` is set from the optimized code: (a) the four cases of t100_probe.jl again;
# (b) an operation on a value known only by its trait, past the split's candidates (through the table), where one
# member's method leaves a call to dispatch: the build compiles that method and refuses the call.
using TraitWorld
include(joinpath(@__DIR__, "t100_probe.jl"))
@trait Sz5 begin
    sz5(x::Sz5)::Int
end
for i in 1:6
    T = Symbol(:M5_, i)
    @eval struct $T; v::Any; end
    @eval sz5(x::$T) = $(i == 6 ? :(length(x.v)::Int) : i)    # M5_6's method: `length` at Any, left to dispatch
    @eval @implement Sz5 $T
end
@enforce_fully_typed through5(xs::Vector{Sz5}) = sz5(xs[1])
raised = try through5(Sz5[M5_6([1, 2])]); false catch e; e isa TraitWorld.NotFullyTypedError || rethrow(); true end
r = fully_typed(through5, (Vector{Sz5},))
println("through5: raises ", raised, ", report fully typed ", isfullytyped(r), ", sites ", length(r.sites))
