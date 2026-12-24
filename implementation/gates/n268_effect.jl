# Gate (finding 740; stage chk4): a function called for its effect. Where every signature of `Callable{A, …}` that takes a call states `Nothing`, the
# function's result is dropped and the compiler sees `nothing`; at every other stated result the call holds it, as before: at `Union{Nothing, Int}` a
# String raises, also where a branch narrowed the use. A box, an array's element, a field, a function passed on, the wrapper, two signatures, a function
# that raises; in a plain and in a trait module, and in a program compiled ahead, which says what the session says. The cases: ../chk4/effect*.jl.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n268_effect.jl
include(joinpath(@__DIR__, "..", "chk4", "expected.jl"))
gate("n268", "effect", "effect_build")
