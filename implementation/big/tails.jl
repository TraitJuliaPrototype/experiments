# tails.jl (E-992): what plain code that is not fully typed pays under one policy, and what fully typed code pays (controls).
#   julia tails.jl            plain code on the changed Julia (the product setting)
#   julia --compile-by-facts=all tails.jl
# Each workload: the first call (compiling included), then the least of 9 further calls. Small on purpose: minutes, a first look.
# TAILS_SEAL=1: this module's functions that it neither exports nor declares public take methods from their owner only
# (the module option of the changed Julia, bit 64), so a call of one is a fact at any signature
get(ENV, "TAILS_SEAL", "0") == "1" && ccall(:jl_set_module_trait_option, Cvoid, (Any, Cint, Cint), Main, 64, 1)
abstract type Shape end
struct Circle <: Shape; r::Float64; end
struct Sq <: Shape; a::Float64; end
struct Rect <: Shape; a::Float64; b::Float64; end
area(s::Circle) = 3.14159 * s.r^2
area(s::Sq) = s.a^2
area(s::Rect) = s.a * s.b
struct Holder; x::Real; end

const N = 200_000
const anys = Any[isodd(i) ? i : Float64(i) for i in 1:N]
const shapes = Shape[i % 3 == 0 ? Circle(i) : i % 3 == 1 ? Sq(i) : Rect(i, 2) for i in 1:N]
const holders = [Holder(isodd(i) ? i : Float64(i)) for i in 1:N]
const miss = Union{Int, Missing}[i % 7 == 0 ? missing : i for i in 1:N]
const floats = rand(N)
const cfg = Dict{String, Any}("a" => 1, "b" => 2.5, "c" => "x", "d" => [1, 2, 3])
const strs = [string(i, ",", i + 1, ",", i * 2.5) for i in 1:20_000]
const tree = Dict{String, Any}("k$i" => Any[i, "s$i", Dict{String, Any}("x" => i, "y" => Any[1.0, 2, "z"])] for i in 1:5_000)

function w_any_sum(); s = 0.0; for x in anys; s += x; end; s; end
function w_shapes(); s = 0.0; for x in shapes; s += area(x); end; s; end
function w_abstract_field(); s = 0.0; for h in holders; s += h.x * 2; end; s; end
function w_small_union(); s = 0; for x in miss; x === missing || (s += x); end; s; end
function w_dict_any(); s = 0.0; for i in 1:N; s += cfg["a"] + cfg["b"] + length(cfg["d"]); end; s; end
function w_typed_kernel(); s = 0.0; @inbounds for i in eachindex(floats); s += sqrt(floats[i]) * 1.5; end; s; end
function w_strings(); n = 0; for l in strs; p = split(l, ','); n += parse(Int, p[1]) + length(p[3]); end; n; end
count_leaves(x::Dict) = sum(count_leaves, values(x); init = 0)
count_leaves(x::Vector) = sum(count_leaves, x; init = 0)
count_leaves(x) = 1
w_tree() = count_leaves(tree)
w_map_any() = length(map(x -> x + 1, anys))
w_sort_by() = sort(floats; by = x -> -x)[1]
w_print() = (io = IOBuffer(); for i in 1:20_000; print(io, i, " ", 1.5i, " ", :sym, " ", (i, "t")); end; position(io))
w_show() = length(sprint(show, tree))
w_collect_generic() = sum(length, [collect(1:k) for k in 1:2_000])

for w in (w_typed_kernel, w_small_union, w_strings, w_sort_by, w_collect_generic, w_print, w_show, w_any_sum, w_shapes, w_abstract_field, w_dict_any, w_tree, w_map_any)
    first = @elapsed w()
    best = minimum(@elapsed(w()) for _ in 1:9)
    println(rpad(nameof(w), 20), " first ", lpad(round(first * 1e3; digits = 1), 8), " ms   steady ", lpad(round(best * 1e3; digits = 3), 9), " ms")
end

if get(ENV, "TAILS_PROFILE", "0") == "1"   # where the two worst spend their time: the flat profile's first lines
    @eval using Profile
    for w in (w_print, w_map_any, w_tree)
        Profile.clear()
        @eval Profile.@profile for _ in 1:20; $w(); end
        println("### profile of ", nameof(w))
        Profile.print(IOContext(stdout, :displaysize => (24, 200)); format = :flat, sortedby = :count, mincount = 25, noisefloor = 0)
    end
end
