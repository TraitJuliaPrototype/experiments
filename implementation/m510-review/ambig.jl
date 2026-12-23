# m510-review: `detect_ambiguities` of Base and Core, and of a module with a bounded type; `methods`, `which` and `hasmethod` where the meet is larger than what is inhabited.   ambig.jl
using TraitWorld, Test
println("Base, Core: ", length(detect_ambiguities(Base, Core)), "; TraitWorld: ", length(detect_ambiguities(TraitWorld)))
module M; using ..TraitWorld; @trait Q; struct HT end; struct Fi{T<:Q}; x::Int; end
f(::Type{T}, ::Fi{T}) where {T} = 1; f(::Type{HT}, ::Any) = 2; g(::Type{T}, ::Fi{T}) where {T} = 1; g(::Type{Int}, ::String) = 2; end
show_(w) = (println(w, ": ambiguities ", [(a.name, a.sig, b.sig) for (a, b) in detect_ambiguities(M)]);
    println("  methods(f, (Type{HT}, Any)) ", length(methods(M.f, (Type{M.HT}, Any))), ", hasmethod ", hasmethod(M.f, (Type{M.HT}, Int)), ", f(HT, 1) = ", Base.invokelatest(M.f, M.HT, 1), ", return ", Base.return_types(M.f, (Type{M.HT}, Any))))
show_("before"); @eval M @implement Q HT; show_("after"); println("f(HT, Fi{HT}(1)): ", try Base.invokelatest(M.f, M.HT, Base.invokelatest(M.Fi{M.HT}, 1)) catch e; typeof(e) end)
