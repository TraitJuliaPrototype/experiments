# P12: P05 across owners. Module A has a member whose serving method calls a function of module F at a field typed Any.
# Module B adds a method of F's function for its own type, which returns an Int as the others do.
include("common.jl")
module F
export weight
weight(x::Int) = 1
weight(x::Float64) = 2
weight(x::String) = 3
end
module A
using TraitWorld, ..F
export Sized, sz, Box
@trait Sized begin
    sz(x::Sized)::Int
end
struct Box; x::Any; end
sz(b::Box) = weight(b.x)
@implement Sized Box
end
tr(() -> A.sz(A.Box(1)), "A.sz(Box(1)) before B")
mod("module B: its own type, its own method of F.weight", quote
module B
using ..F
struct Mine end
F.weight(::Mine) = 4
end
end)
tr(() -> length(methods(F.weight)), "methods of F.weight")
tr(() -> A.sz(A.Box(1)), "A.sz(Box(1)) after B")
tr(() -> F.weight(B.Mine()), "F.weight(B.Mine())")
println("--- the same with A's serving method annotated ::Int")
module A2
using TraitWorld, ..F
@trait Sized2 begin
    sz2(x::Sized2)::Int
end
struct Box2; x::Any; end
sz2(b::Box2)::Int = weight(b.x)
@implement Sized2 Box2
end
module F2x; end
mod("module B2: a fifth method", quote
module B2
using ..F
struct Mine2 end
F.weight(::Mine2) = 5
end
end)
tr(() -> length(methods(F.weight)), "methods of F.weight")
