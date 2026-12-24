# The control of the measure: a trait over functions of Base's that have few methods, which GT-37 found to end plain instances (`oftype`, `isless`).
module OpsControl
using TraitWorld
@trait_module
@trait Few begin
    Base.oftype(a::Few, n::Int)::Self
    Base.isless(a::Few, b::Self)::Bool
    Base.copysign(a::Few, b::Self)::Self
end
end
