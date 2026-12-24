module P
using TraitWorld
@warn_not_fully_typed @trait_module
@trait OrderedKey begin
    Base.isless(a::OrderedKey, b::Self)::Bool
    Base.isequal(a::OrderedKey, b::Self)::Bool
end
@implement OrderedKey String
@implement OrderedKey Bool
struct SM{K<:OrderedKey,V}; ks::Vector{K}; vs::Vector{V}; end
# map
f1(f::Callable{Tuple{V}}, m::SM{K,V}) where {K<:OrderedKey,V} = SM(m.ks, map(f, m.vs))
build(ks::Vector{K}, vs::Vector{W}) where {K<:OrderedKey,W} = SM{K,W}(ks, vs)
f2(f::Callable{Tuple{V}}, m::SM{K,V}) where {K<:OrderedKey,V} = build(m.ks, map(f, m.vs))
f3(f::Callable{Tuple{V},Any}, m::SM{K,V}) where {K<:OrderedKey,V} = build(m.ks, map(f, m.vs))
f4(f::F, m::SM{K,V}) where {K<:OrderedKey,V,F<:Callable{Tuple{V}}} = build(m.ks, map(f, m.vs))
f5(f::Function, m::SM{K,V}) where {K<:OrderedKey,V} = build(m.ks, map(f, m.vs))
f6(f::Callable{Tuple{V},W}, m::SM{K,V}, ::Type{W}) where {K<:OrderedKey,V,W} = build(m.ks, W[f(v) for v in m.vs])
f7(f::Callable{Tuple{V}}, m::SM{K,V}) where {K<:OrderedKey,V} = (W = Base.promote_op(f, V); f6(f, m, W))
f8(f::Callable{Tuple{V}}, m::SM{K,V}) where {K<:OrderedKey,V} = f6(f, m, Base.promote_op(f, V))
# groupby
function group(ks::Vector{K}, xs::Vector{X}) where {K<:OrderedKey,X}
    d = SM{K,Vector{X}}(K[], Vector{X}[])
    for (k, x) in zip(ks, xs); push!(d.ks, k); push!(d.vs, X[x]); end
    return d
end
f10(f::Callable{Tuple{X}}, xs::Vector{X}) where {X} = group(map(f, xs), xs)
group2(ks::Vector{K}, xs::Vector{X}) where {K<:OrderedKey,X} = group(ks, xs)
group2(ks::Vector, xs::Vector) = throw(ArgumentError("keys without an order"))
f11(f::Callable{Tuple{X}}, xs::Vector{X}) where {X} = group2(map(f, xs), xs)
f12(f::Callable{Tuple{X},K}, xs::Iterable{X}, ::Type{K}) where {X,K<:OrderedKey} = (d = SM{K,Vector{X}}(K[], Vector{X}[]); for x in xs; push!(d.ks, f(x)); push!(d.vs, X[x]); end; d)
# rolling
f20(f::Callable{Tuple{Vector{T}}}, items::Iterable{T}, n::Int) where {T} = (w = T[]; [f(w) for x in items if (push!(w, x); length(w) > n)])
f21(f::Callable{Tuple{Vector{T}},R}, items::Iterable{T}, n::Int, ::Type{R}) where {T,R} = (w = T[]; R[f(w) for x in items if (push!(w, x); length(w) > n)])
f22(f::Callable{Tuple{Vector{T}},R}, items::Iterable{T}, n::Int, ::Type{R}) where {T,R} = (w = T[]; out = R[]; for x in items; push!(w, x); length(w) > n && push!(out, f(w)); end; out)
const m = SM(["a", "b"], [1.0, -2.0])
const RUNS = [() -> f1(abs, m), () -> f2(abs, m), () -> f3(abs, m), () -> f4(abs, m), () -> f5(abs, m), () -> f6(abs, m, Float64), () -> f7(abs, m), () -> f8(abs, m),
  () -> f10(iseven, [1, 2]), () -> f11(iseven, [1, 2]), () -> f12(iseven, [1, 2], Bool), () -> f20(sum, [1, 2, 3], 2), () -> f21(sum, [1, 2, 3], 2, Int), () -> f22(sum, [1, 2, 3], 2, Int),
  () -> Core.Compiler.return_type(f2, Tuple{typeof(abs), typeof(m)}), () -> Core.Compiler.return_type(f10, Tuple{typeof(iseven), Vector{Int}}), () -> Core.Compiler.return_type(f20, Tuple{typeof(sum), Vector{Int}, Int})]
end
