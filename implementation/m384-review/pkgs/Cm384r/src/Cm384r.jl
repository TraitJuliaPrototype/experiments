# 200 methods whose lists are made in a random order of four kinds of instances: at a type with a hash (H), with none (N),
# and both at a stand-in (S, Z), which the image leaves out. 40 callees with callers compiled into the image.
module Cm384r
using Random
struct S end
get(ENV, "M384R_NONE", "") == "1" || ccall(:jl_set_standin, Cvoid, (Any,), S)
struct A{i} end
const Tag = Tuple{Union{Int,Nothing},Int}
inst(f, @nospecialize(T)) = (m = only(methods(f)); Base.specialize_method(m, Tuple{typeof(f),T}, Core.svec()))
typ(k, i) = k === :H ? A{i} : k === :N ? Union{A{i},Symbol} : k === :S ? Tuple{S,A{i}} : Union{S,A{i}}
const NF = 200
const MADE = [Tuple{Symbol,Int}[] for _ in 1:NF]           # what each method's list was given
rng = Xoshiro(parse(Int, get(ENV, "M384R_SEED", "1")))
for k in 1:NF
    f = Symbol(:f, k); @eval $f(x) = $k
    # the weights of the four kinds and the number differ by method, so that some lists hold one kind only
    w = [rand(rng, (0, 1, 5)) for _ in 1:4]; sum(w) == 0 && (w[4] = 1)
    bag = reduce(vcat, [fill(s, n) for (s, n) in zip((:H, :N, :S, :Z), w)])
    for i in 1:rand(rng, (1, 2, 3, 7, 12, 20, 33, 60))
        s = rand(rng, bag); inst(getfield(@__MODULE__, f), typ(s, i)); push!(MADE[k], (s, i))
    end
end
# callees: `g_k(x)`, their callers `c_k_i` at A{i}, and one at a tuple that may hold `nothing`
const NG = 40; const NC = 6
for k in 1:NG
    g = Symbol(:g, k); @eval @noinline $g(x) = 1
    for i in 1:NC
        c = Symbol(:c, k, :_, i); @eval $c(x::A{$i}) = $g(x) + 0
    end
    n = Symbol(:n, k); @eval $n(v::Vector{Tag}) = $g(v[1]) + 0
    for i in shuffle(rng, 0:NC+1)
        i == 0 ? precompile(getfield(@__MODULE__, n), (Vector{Tag},)) :
        i > NC ? (inst(getfield(@__MODULE__, g), S); iseven(k) && inst(getfield(@__MODULE__, g), Union{S,Int})) :
        precompile(getfield(@__MODULE__, Symbol(:c, k, :_, i)), (A{i},))
    end
end
# a single instance at a stand-in that the image reaches all the same
h1(x) = 1; const HELD1 = inst(h1, S)
h2(x) = 1; inst(h2, Int); const HELD2 = inst(h2, S)
end
