# project: TraitWorld
# Gate (E-1011, finding 1090): the check of a recursion ends, whatever the images hold. A value of an abstract type at a call of the package's own is
# read at a stand-in. Named by the call, whose types hold the stand-in of the turn before, each turn had one of its own, and no frame met itself.
# - `rot2`, `rot3`: a recursion that passes on the value it was given and reads another, two and three abroad at once;
# - `far`: two such functions that call each other; `inner`: one read out of a tuple;
# - `two`: two values of one abstract type stay two: `same(a, b)` of one type is refused at them.
#     julia --project=<TraitWorld> n377_a_recursion_meets_itself.jl
using TraitWorld, Test
const TW = TraitWorld
include_string(Main, raw"""
module Rec
using TraitWorld
@warn_not_fully_typed @trait_module
export rot2, rot3, far, inner, same_two
abstract type Node end
struct Leaf <: Node; n::Int; end
struct Pair_ <: Node; n::Int; end
const Cells = Vector{Node}
read_(c::Cells, i::Int)::Node = c[i]
rot2(c::Cells, n::Int)::Int = _rot2(c, read_(c, 1), read_(c, 2), n)
_rot2(c::Cells, a::Node, b::Node, n::Int) = n == 0 ? 0 : _rot2(c, b, read_(c, n), n - 1)
rot3(c::Cells, n::Int)::Int = _rot3(c, read_(c, 1), read_(c, 2), read_(c, 3), n)
_rot3(c::Cells, a::Node, b::Node, d::Node, n::Int) = n == 0 ? 0 : _rot3(c, d, a, read_(c, n), n - 1)
far(c::Cells, n::Int)::Int = _far(c, read_(c, 1), read_(c, 2), n)
_far(c::Cells, a::Node, b::Node, n::Int) = n == 0 ? 0 : _near(c, b, read_(c, n), n - 1)
_near(c::Cells, a::Node, b::Node, n::Int) = n == 0 ? 1 : _far(c, b, read_(c, n), n - 1)
inner(c::Cells, n::Int)::Int = _inner(c, (read_(c, 1), read_(c, 2)), n)
_inner(c::Cells, ab::Tuple{Node,Node}, n::Int) = n == 0 ? 0 : _inner(c, (ab[2], read_(c, n)), n - 1)
same_two(c::Cells)::Int = _two(c, read_(c, 1), read_(c, 2))
_two(c::Cells, a::Node, b::Node) = _same(a, b)
_same(a::T, b::T) where {T<:Node} = 1
end
""")
r = @timed check_fully_typed(Rec)
show(stdout, MIME"text/plain"(), r.value); println("\n", round(r.time; digits = 1), " s")
verdict(n) = only(v.verdict for v in r.value.check.verdicts if v.method.name === n)
@testset "a recursion meets itself" begin
    for n in (:rot2, :rot3, :far, :inner); @test verdict(n) === :pass; end
    @test verdict(:same_two) !== :pass
    c = Rec.Node[Rec.Leaf(1), Rec.Pair_(2), Rec.Leaf(3), Rec.Leaf(4)]
    @test Rec.rot2(c, 4) == Rec.rot3(c, 4) == Rec.far(c, 4) == Rec.inner(c, 4) == 0
end
println("n377_a_recursion_meets_itself: OK")
