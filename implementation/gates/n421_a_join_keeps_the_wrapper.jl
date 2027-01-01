# project: TraitWorld
# Gate (compiler §4.9; E-1023): the join of two types of one wrapper keeps the wrapper where a membership met its bound, as where a declared
# supertype did: `typejoin`, the element types Julia works out, and inference's joins. A join still reads no membership: `V`, which asks nothing,
# and the members themselves join as before.
using TraitWorld
const CC = Base.Compiler
@trait Marked begin; end
struct M end;           @implement Marked M
struct D <: Marked end; @implement Marked D
struct W{P, X<:Marked}; p::P; x::X; end
struct V{P, X}; p::P; x::X; end
abstract type AW{X<:Marked} end
struct C1{X<:Marked} <: AW{X}; x::X; end
struct C2{X<:Marked} <: AW{X}; x::X; end
const L = CC.fallback_lattice
join(a, b) = typejoin(Base.inferencebarrier(a), Base.inferencebarrier(b))
pick(b, t) = b ? W(1, t) : W(1.0, t)
loop(n, t) = (x = W(1, t); for i in 1:n; x = W(1.0, t); end; x)
many(n, t) = n == 1 ? W(1, t) : n == 2 ? W(1.0, t) : n == 3 ? W("a", t) : n == 4 ? W('a', t) : W(0x1, t)
lit(t) = [W(1, t), W(1.0, t)]
for T in (D, M)
    t = T()
    @assert join(W{Int,T}, W{Float64,T}) === (W{P,T} where P)
    @assert join(W{Int,T}, W) === join(W, W{Int,T}) === W
    @assert join(W{Int,T}, W{Int}) === W{Int}
    @assert join(C1{T}, C2{T}) === AW{T} && join(C1{T}, AW) === AW
    @assert join(Tuple{W{Int,T}}, Tuple{W}) === Tuple{W} && join(Tuple{W{Int,T},Int}, Tuple{W{Float64,T},Int}) === Tuple{W{P,T} where P, Int}
    @assert join(Vector{W{Int,T}}, Vector{<:W}) == Vector{<:W}
    @assert join(Union{W{Int,T},Nothing}, W) === Union{Nothing, W} || join(W{Int,T}, Union{W,Nothing}) === Union{Nothing, W}
    @assert [W(1, t), W(1.0, t)] isa Vector{W{P,T} where P} && [C1(t), C2(t)] isa Vector{AW{T}}
    @assert map(i -> pick(i == 1, t), 1:2) isa Vector{W{P,T} where P} && [pick(i == 1, t) for i in 1:2] isa Vector{W{P,T} where P}
    @assert vcat([W(1, t)], W[W(1.0, t)]) isa Vector{W} && valtype(Dict(1 => W(1, t), 2 => W(1.0, t))) === (W{P,T} where P)
    @assert CC.tmerge(L, W{Int,T}, W) === W && CC.tmerge(L, C1{T}, AW) === AW && CC.tmerge(L, W{Int,T}, W{Float64,T}) == Union{W{Int,T}, W{Float64,T}}
    @assert Base.infer_return_type(pick, (Bool, T)) === Union{W{Int,T}, W{Float64,T}} === Base.infer_return_type(loop, (Int, T))
    @assert Base.infer_return_type(many, (Int, T)) === (W{P,T} where P)
    @assert Base.infer_return_type(lit, (T,)) === Vector{W{P,T} where P}
end
@assert join(W{Int,M}, W{Int,D}) === W{Int} && join(W{Int,M}, W{Float64,D}) === W && CC.tmerge(L, W{Int,M}, W{Int,D}) === Union{W{Int,M}, W{Int,D}}
@assert join(V{Int,M}, V{Float64,M}) === (V{P,M} where P) && join(V{Int,M}, V{P,X} where {P,X<:Marked}) === V && join(V{Int,M}, V{Int,D}) === V{Int}
@assert join(M, D) === join(M, Marked) === Any && join(Tuple{M}, Tuple{D}) === Tuple{Any} && [M(), D()] isa Vector{Any}
println("n421_a_join_keeps_the_wrapper: OK")
