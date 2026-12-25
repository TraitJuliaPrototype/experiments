# ways-trait.jl: the shapes program with its function an operation of a trait (the fourth way back). Run with --project=<TraitWorld>.
using TraitWorld
module G
using TraitWorld
@trait_module
export Shape, area, Circle, Sq, Rect
@trait Shape begin
    area(s::Shape)::Float64
end
struct Circle; r::Float64; end; struct Sq; a::Float64; end; struct Rect; a::Float64; b::Float64; end
area(s::Circle) = 3.14159 * s.r^2; area(s::Sq) = s.a^2; area(s::Rect) = s.a * s.b
@implement Shape Circle; @implement Shape Sq; @implement Shape Rect
end
using .G
const N = 200_000
const shapes = Shape[i % 3 == 0 ? Circle(i) : i % 3 == 1 ? Sq(i) : Rect(i, 2) for i in 1:N]
w() = (s = 0.0; for x in shapes; s += area(x); end; s)
w(); println("WAY\tshapes, an operation of a trait\t", round(1e3 * minimum(@elapsed(w()) for _ in 1:9), digits = 3), "\t", typeof(shapes))
