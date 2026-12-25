# ways.jl: the ways back of the three programs above twice plain's time under `all` (../big/tails.jl): owner-only functions, a declared result, concrete types,
# a trait. The least of nine calls of each, after the first; run in one process per setting.
get(ENV, "TAILS_SEAL", "0") == "1" && ccall(:jl_set_module_trait_option, Cvoid, (Any, Cint, Cint), Main, 64, 1)    # as in tails.jl
const N = 200_000
const anys = Any[isodd(i) ? i : Float64(i) for i in 1:N]
const reals = Union{Int,Float64}[isodd(i) ? i : Float64(i) for i in 1:N]
const tree = Dict{String,Any}("k$i" => Any[i, "s$i", Dict{String,Any}("x" => i, "y" => Any[1.0, 2, "z"])] for i in 1:5_000)
count_leaves(x::Dict) = sum(count_leaves, values(x); init = 0)
count_leaves(x::Vector) = sum(count_leaves, x; init = 0)
count_leaves(x) = 1
# the result declared
leaves_d(x::Dict)::Int = sum(leaves_d, values(x); init = 0)
leaves_d(x::Vector)::Int = sum(leaves_d, x; init = 0)
leaves_d(x)::Int = 1
# a loop in the place of the library's `sum`: no tuple of an element and a state
leaves_l(x::Dict) = (n = 0; for v in values(x); n += leaves_l(v)::Int; end; n)
leaves_l(x::Vector) = (n = 0; for v in x; n += leaves_l(v)::Int; end; n)
leaves_l(x) = 1
# a type that says what a tree holds
struct Tree; leaf::Int; kids::Vector{Tree}; end
totree(x::Union{Dict,Vector}) = Tree(0, Tree[totree(v) for v in (x isa Dict ? values(x) : x)])
totree(x) = Tree(1, Tree[])
const typed = totree(tree)
leaves_t(x::Tree) = x.leaf + sum(leaves_t, x.kids; init = 0)
loop_map(f, v) = (out = Vector{Any}(undef, length(v)); for i in eachindex(v); out[i] = f(v[i]); end; out)
abstract type Shape end
struct Circle <: Shape; r::Float64; end; struct Sq <: Shape; a::Float64; end; struct Rect <: Shape; a::Float64; b::Float64; end
area(s::Circle) = 3.14159 * s.r^2; area(s::Sq) = s.a^2; area(s::Rect) = s.a * s.b
aread(s::Shape)::Float64 = area(s)
const shapes = Shape[i % 3 == 0 ? Circle(i) : i % 3 == 1 ? Sq(i) : Rect(i, 2) for i in 1:N]
P = ["tree, as written" => () -> count_leaves(tree), "tree, results declared" => () -> leaves_d(tree), "tree, a loop, results asserted" => () -> leaves_l(tree), "tree, a concrete type" => () -> leaves_t(typed),
    "map_any, as written" => () -> length(map(x -> x + 1, anys)), "map_any, the closure's result declared" => () -> length(map(x -> (x + 1)::Union{Int,Float64}, anys)),
    "map_any, a union for `Any`" => () -> length(map(x -> x + 1, reals)), "map_any, a loop over the indices" => () -> length(loop_map(x -> x + 1, anys)),
    "shapes, as written" => () -> (s = 0.0; for x in shapes; s += area(x); end; s), "shapes, a declared result" => () -> (s = 0.0; for x in shapes; s += aread(x); end; s), "shapes, a call's result asserted" => () -> (s = 0.0; for x in shapes; s += area(x)::Float64; end; s)]
for (n, f) in P; f(); t = minimum(@elapsed(f()) for _ in 1:9); println("WAY\t", n, "\t", round(1e3t, digits = 3)); end
