module P
using TraitWorld
@warn_not_fully_typed @trait_module
struct SM{K,V}; ks::Vector{K}; vs::Vector{V}; end
f1(f::Callable{Tuple{V}}, m::SM{K,V}) where {K,V} = mv(f, m, Base.promote_op(f, V))
mv(f::Callable{Tuple{V}}, m::SM{K,V}, ::Type{W}) where {K,V,W} = SM{K,W}(m.ks, @assume map(f, m.vs)::Vector{W})
f2(f::Callable{Tuple{V}}, m::SM{K,V}) where {K,V} = mv2(f, m, eltype(map(f, m.vs)))
mv2(f::Callable{Tuple{V}}, m::SM{K,V}, ::Type{W}) where {K,V,W} = SM{K,W}(m.ks, @assume map(f, m.vs)::Vector{W})
f3(f::Callable{Tuple{V}}, m::SM{K,V}) where {K,V} = mv3(m.ks, map(f, m.vs))
mv3(ks::Vector{K}, vs::AbstractVector{W}) where {K,W} = SM{K,W}(ks, collect(vs))
f4(f::Callable{Tuple{V}}, m::SM{K,V}) where {K,V} = mv4(m.ks, map(f, m.vs))
mv4(ks::Vector{K}, vs::Vector{W}) where {K,W} = SM(ks, vs)
f5(f::Callable{Tuple{V}}, m::SM{K,V}) where {K,V} = mv4(m.ks, @assume map(f, m.vs)::Vector)
f6(f::Callable{Tuple{X}}, xs::Vector{X}) where {X} = grp(map(f, xs), xs)
function grp(ks::Vector{K}, xs::Vector{X}) where {K,X}
    d = SM{K,Vector{X}}(K[], Vector{X}[])
    for (k, x) in zip(ks, xs)
        i = @assume searchsortedfirst(d.ks, k)::Int
        i <= length(d.ks) && isequal(d.ks[i], k) || (insert!(d.ks, i, k); insert!(d.vs, i, X[]))
        push!(d.vs[i], x)
    end
    return d
end
f7(ks::Vector{K}, k::K) where {K} = searchsortedfirst(ks, k)
f8(ks::Vector{K}, k::K) where {K} = @assume searchsortedfirst(ks, k)::Int
f9(ks::Vector{K}, k::K, i::Int) where {K} = i <= length(ks) && isequal(ks[i], k)
f10(k::K) where {K} = string(k)
f11(ks::Vector{K}) where {K} = string.(ks)
f12(ks::Vector{K}) where {K} = String[string(k) for k in ks]
f13(ks::Vector{String}) = maximum(textwidth, ks)
f14(io::IO, ks::Vector{K}) where {K} = join(io, ks, ", ")
f15(io::IO, ks::Vector{K}) where {K} = (@assume join(io, ks, ", ")::Nothing; nothing)
const m = SM(["a", "b"], [1.0, -2.0])
const RUNS = [() -> f1(abs, m), () -> f2(abs, m), () -> f3(abs, m), () -> f4(abs, m), () -> f5(abs, m), () -> f6(iseven, [1, 2, 4])]
end
