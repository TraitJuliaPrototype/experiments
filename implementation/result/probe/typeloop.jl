# What the place-by-place test costs where its fast path does not settle the value (finding 1219): a loop of trait code over a vector of a trait that has a type for a member, its elements
# types, and its elements structs (the fast path). ns per element, the least of 30 runs over 10,000 elements.     julia --project=<TraitWorld> typeloop.jl
module M
using TraitWorld
@trait_module
@trait Ty begin; nm(x::Ty)::Int; end
struct S1; end; nm(::S1) = 1; @implement Ty S1
nm(::Type{Int}) = 2; @implement Ty Type{Int}
@trait No begin; no(x::No)::Int; end
struct S2; end; no(::S2) = 1; @implement No S2
count_(v) = (n = 0; for t in v; n += 1; end; n)
calls(v::Vector{Ty}) = (n = 0; for t in v; n += nm(t); end; n)
calls(v::Vector{No}) = (n = 0; for t in v; n += no(t); end; n)
end
best(f, v) = (f(v); round(minimum(@elapsed(f(v)) for _ in 1:30) / length(v) * 1e9; digits = 2))
for (what, v) in (("elements that are types", M.Ty[Int for _ in 1:10^4]), ("elements that are structs", M.Ty[M.S1() for _ in 1:10^4]), ("a trait with no type for a member", M.No[M.S2() for _ in 1:10^4]))
    Base.invokelatest(() -> println(rpad(what, 36), "counted ", best(M.count_, v), " ns, one call each ", best(M.calls, v), " ns"))
end
