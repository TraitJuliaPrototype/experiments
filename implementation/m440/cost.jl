# m440 (E-859): what plain code pays: new parametric types, declarations, applications at run time.      cost.jl
using TraitWorld
@trait Q
struct HT end; struct HU end; @implement Q HU
struct P3{T,N}; a::Vector{T}; b::Union{Nothing,Tuple{T,Int}}; c::Dict{Int,T}; end          # plain fields
struct Fi{T<:Q}; x::T; end; struct Node{T}; v::Union{Nothing,Fi{T}}; end; struct Direct{T<:Q}; x::T; end
struct Rec{T}; k::Vector{Rec{T}}; a::Fi{T}; b::Vector{Fi{T}}; n::Node{T}; end
@noinline app(@nospecialize(F), @nospecialize(T)) = F{T}; @noinline app(@nospecialize(F), @nospecialize(T), @nospecialize(S)) = F{T,S}
function new_types(k0, n); t = time_ns(); for i in k0:k0+n-1; app(P3, Int, i); end; (time_ns() - t) / n; end
const B = Base.inferencebarrier
const SINK = Ref{Any}()
function ns(f::F) where F; m = typemax(UInt64); for _ in 1:20; t = time_ns(); for _ in 1:2000; SINK[] = f(); end; m = min(m, time_ns() - t); end; round(m / 2000; digits = 1); end
new_types(1, 10); a = minimum(new_types(1000k, 1000) for k in 1:30)
decl(k) = (M = Module(); t = time_ns(); for i in 1:100; Core.eval(M, Meta.parse("struct S$i{T}; a::Vector{S$i{T}}; b::T; c::Union{Nothing,S$i{Int}}; end")); end; (time_ns() - t) / 1e5)
decl(0); d = minimum(decl(k) for k in 1:5)
println("new type ", round(a), " ns; declaration ", round(d; digits = 1), " us; applied: Vector ", ns(() -> app(B(Vector), Int)), ", Set ", ns(() -> app(B(Set), Int)), ", Dict ", ns(() -> app(B(Dict), Int, Int)), ", P3 ", ns(() -> app(B(P3), Int, 5)),
    ", Direct ", ns(() -> app(B(Direct), HU)), ", Node ", ns(() -> app(B(Node), HU)), ", Rec ", ns(() -> app(B(Rec), HU)))
