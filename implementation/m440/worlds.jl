# m440 (E-856): tasks that apply and use the same new types beside a declaration of the membership.      worlds.jl
using TraitWorld
@trait Q
bad = 0
for k in 1:40
    M = Module(gensym(:w)); Core.eval(M, :(using TraitWorld; using ..Main: Q))
    Core.eval(M, Meta.parseall("struct HT; x::Int; end; struct Fi{T<:Q}; x::T; end; struct Node{T}; v::Fi{T}; end; mutable struct Tree{T}; k::Vector{Tree{T}}; n::Node{T}; end; struct W{S,T}; s::S; t::Tree{T}; end
        mk(x::T, i) where T = (n = Node{T}(Fi{T}(x)); t = Tree{T}(Tree{T}[], n); W{Val{i},T}(Val(i), Tree{T}([t], n)).t.k[1].n.v.x.x)"))
    go = Threads.Atomic{Bool}(false); out = [Threads.@spawn begin
        while !go[]; GC.safepoint(); end; r = Any[]
        for i in 1:30; push!(r, try Base.invokelatest(M.mk, M.HT(5), i % 7) catch e; e isa TypeError ? :raises : e end); yield(); end; r end for _ in 1:3]
    go[] = true; k % 2 == 0 && yield(); Core.eval(M, :(@implement Q HT)); rs = fetch.(out)
    last = [Base.invokelatest(M.mk, M.HT(5), i) for i in 0:6]
    ok = all(r -> all(x -> x === :raises || x === 5, r) && issorted(r .=== 5), rs) && all(==(5), last) && fieldtype(M.Tree{M.HT}, :k) === Vector{M.Tree{M.HT}} && sizeof(M.Node{M.HT}) == 8
    ok || (global bad += 1; println("round ", k, " WRONG ", unique(vcat(rs...))))
end
println("40 rounds, wrong ", bad, bad == 0 ? "  right" : "  WRONG"); exit(bad == 0 ? 0 : 1)
