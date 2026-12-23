# m510-review (E-896): what a membership ends. n callers are compiled that rest on nothing the membership changes; how many are ended?
# A set with a bounded parameter, `PB{E<:R}`, has a family, `PB{T} Vector{T}`; then memberships in sets that have nothing to do with it.
using TraitWorld
@trait Q; @trait R; @trait PB{E<:R}; @trait U; @trait Z <: Q
struct A1 end; struct A2 end; struct A3 end; struct A4 end; struct HU end
@implement PB{T} Vector{T} where {T}
@implement R A1
@implement Q Matrix{T} where {T<:R}
g(x::PB) = 1; g(x) = 2; gq(x::Q) = 1; gq(x) = 2; tq(::Type{T}) where {T} = T <: Q; tp(::Type{T}) where {T} = T <: PB
const F = Any[]
for T in (Int, Float64, String, HU, A1, Symbol, Bool, Char)
    push!(F, "g(Vector{$T})" => eval(:(() -> g($(T[]))))); push!(F, "gq(Matrix{$T})" => eval(:(() -> gq($(Matrix{T}(undef, 0, 0))))))
    push!(F, "tq $T" => eval(:(() -> tq(Matrix{$T})))); push!(F, "tp $T" => eval(:(() -> tp(Vector{$T}))))
end
live(f) = (m = only(methods(f)); mi = m.specializations; mi isa Core.MethodInstance || return false; isdefined(mi, :cache) && mi.cache.max_world == typemax(UInt))
function round(what, s)
    for (_, f) in F; Base.invokelatest(f); Base.invokelatest(f); end
    l0 = count(p -> live(p[2]), F)
    t = @elapsed inv = (l = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); Core.eval(Main, Meta.parse(s)); ccall(:jl_debug_method_invalidation, Any, (Cint,), 0); count(x -> x isa Core.CodeInstance || x isa Core.MethodInstance, l))
    dead = [n for (n, f) in F if !live(f)]
    println(rpad(what, 46), "callers live before ", l0, ", ended ", length(dead), " of ", length(F), "; code ended in all ", inv, "  ", join(first(dead, 6), ", "))
end
round("(warm)", "@implement U A4")
round("an unrelated set, a new type", "@implement U A2")
round("an unrelated set, a second type", "@implement U A3")
round("an unrelated set, Int", "@implement U Int")
round("a set under Q, a new type", "@implement Z A2")
round("Q itself, a new type", "@implement Q A3")
round("the bound R, a new type", "@implement R A2")
round("the bound R, Int (g, gq, tq, tp of Int change)", "@implement R Int")
